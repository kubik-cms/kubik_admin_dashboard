# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class ScheduledPublishes < Base
        include ListPanel

        def initialize
          super(id: :scheduled, title: "Scheduled to publish", width: :half)
        end

        def visible?(context)
          content_models_visible?(context)
        end

        def render(arbre, context)
          render_list_panel(
            arbre,
            context,
            rows: merged_rows(context),
            empty_message: "Nothing scheduled to go live."
          ) do |page_rows|
            table_for page_rows, class: "kubik_table kubik_table--zebra" do
              column("Publishes") { |row| row[:at] && I18n.l(row[:at], format: :short) }
              column("Item") { |row| link_to row[:label], row[:url] }
              column("Type", :type_label)
            end
          end
        end

        private

        def content_models_visible?(context)
          context.config.resolved_content_resource_classes.any? do |klass|
            context.can?(:read, klass) && PublishingScopes.publishable?(klass)
          end
        end

        def merged_rows(context)
          limit = context.config.list_total_limit
          rows = []

          context.config.resolved_content_resource_classes.each do |klass|
            next unless context.can?(:read, klass)
            next unless PublishingScopes.publishable?(klass)

            PublishingScopes.scheduled_scope(klass).limit(limit).each do |record|
              opts = klass.kubik_publishable_opts
              at = record.read_attribute(opts[:column])
              row = CrossModelRows.row_for(context, record, klass, at: at, sort_at: at)
              rows << row if row
            end
          end

          rows.sort_by { |row| row.fetch(:sort_at) }.first(limit)
        end
      end
    end
  end
end
