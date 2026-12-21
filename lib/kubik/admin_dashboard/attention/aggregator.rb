# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Attention
      module Aggregator
        SEVERITY_RANK = ContentChecksSource::SEVERITY_RANK

        module_function

        def items(context, limit:)
          sources = default_sources + Array(context.config.attention_sources)
          merged = sources.flat_map { |source| invoke(source, context, limit: limit * 2) }
          merged.sort_by { |item| [SEVERITY_RANK.fetch(item.severity, 9), -(item.at&.to_i || 0)] }
               .first(limit)
        end

        def default_sources
          sources = []
          sources << ContentChecksSource if ContentChecksSource.checks_available?
          sources
        end

        def invoke(source, context, limit:)
          if source.respond_to?(:call)
            source.call(context, limit: limit)
          else
            source.new.call(context, limit: limit)
          end
        rescue StandardError => e
          Rails.logger.warn("[kubik_admin_dashboard] attention source #{source} failed: #{e.message}")
          []
        end
      end
    end
  end
end