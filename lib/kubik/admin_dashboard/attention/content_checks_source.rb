# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Attention
      class ContentChecksSource
        SEVERITY_RANK = { red: 0, amber: 1, unknown: 2, green: 3 }.freeze

        def self.call(context, limit:)
          return [] unless checks_available?

          items = []
          report_model = KubikMetatagable.configuration.content_checks_report_model.constantize
          classes = context.config.resolved_content_resource_classes

          classes.each do |klass|
            break if items.size >= limit * 3

            report_model
              .where(checkable_type: klass.name)
              .includes(:checkable)
              .find_each do |report|
              collect_report_item!(items, context, report)
            rescue StandardError => e
              Rails.logger.warn(
                "[kubik_admin_dashboard] attention skip #{report.checkable_type}##{report.checkable_id}: #{e.message}"
              )
            end
          end

          items.sort_by { |item| [SEVERITY_RANK.fetch(item.severity, 9), -(item.at&.to_i || 0)] }
               .first(limit)
        end

        def self.classify_report(checkable, report)
          if defined?(Kubik::Reporting::PersistedSummary)
            summary = Kubik::Reporting::PersistedSummary.for(checkable, host: nil)
            return classify_summary(summary)
          end

          payload = report.report
          return [:unknown, "Not checked yet"] if payload.blank?

          checks = payload["checks"] || payload[:checks] || {}
          summary = checks.transform_values do |entry|
            defined?(Kubik::Reporting::Registry) ? Kubik::Reporting::Registry.normalize_result(entry) : entry
          end
          classify_summary(summary)
        end

        def self.classify_summary(summary)
          statuses = summary.values.map { |entry| normalize_status(entry) }
          severity = worst_status(statuses)

          reason =
            case severity
            when :red then issue_summary(summary, :red)
            when :amber then issue_summary(summary, :amber)
            when :unknown then "Checks need to run"
            else "OK"
            end

          [severity, reason]
        end

        def self.normalize_status(entry)
          (entry[:status] || entry["status"] || :unknown).to_sym
        end

        def self.worst_status(statuses)
          return :unknown if statuses.blank?
          return :red if statuses.include?(:red)
          return :amber if statuses.include?(:amber)
          return :unknown if statuses.include?(:unknown)

          :green
        end

        def self.issue_summary(summary, target)
          parts = summary.filter_map do |key, entry|
            status = normalize_status(entry)
            next unless status == target

            findings = Array(entry[:findings] || entry["findings"])
            count = findings.size
            label = key.to_s.tr("_", " ")
            count.positive? ? "#{label}: #{count}" : label
          end
          parts.presence&.join(", ") || target.to_s.capitalize
        end

        def self.collect_report_item!(items, context, report)
          checkable = report.checkable
          return if checkable.nil?

          unless PublishingScopes.attention_eligible?(
            checkable,
            include_drafts: context.config.attention_include_drafts
          )
            return
          end

          severity, reason = classify_report(checkable, report)
          return if severity == :green

          url = RecordPaths.admin_path(checkable, context.helpers)
          return if url.blank?

          items << AttentionItem.new(
            label: RecordLabel.for(checkable),
            type_label: RecordLabel.type_label(checkable.class),
            reason: reason,
            severity: severity,
            url: url,
            at: report.updated_at
          )
        end

        def self.checks_available?
          defined?(KubikMetatagable) &&
            defined?(Kubik::ContentChecksReport) &&
            Kubik::ContentChecksReport.table_available?
        rescue StandardError
          false
        end
      end
    end
  end
end