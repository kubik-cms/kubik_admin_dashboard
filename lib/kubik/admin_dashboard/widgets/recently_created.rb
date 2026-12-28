# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class RecentlyCreated < Base
        include ListPanel

        def initialize
          super(id: :recently_created, title: "Recently created", width: :half)
        end

        def visible?(context)
          content_models_visible?(context)
        end

        def render(arbre, context)
          render_list_panel(
            arbre,
            context,
            rows: merged_rows(context),
            empty_message: "No recent content."
          ) do |page_rows|
            table_for page_rows, class: "kubik_table kubik_table--zebra" do
              column("Created") { |row| row[:at] && I18n.l(row[:at], format: :short) }
              column("Item") { |row| link_to row[:label], row[:url] }
              column("Type", :type_label)
            end
          end
        end

        private

        def content_models_visible?(context)
          context.config.resolved_content_resource_classes.any? { |klass| context.can?(:read, klass) }
        end

        def merged_rows(context)
          limit = context.config.list_total_limit
          rows = []

          context.config.resolved_content_resource_classes.each do |klass|
            next unless context.can?(:read, klass)

            PublishingScopes.recently_created_scope(klass).limit(limit).each do |record|
              at = record.created_at
              row = CrossModelRows.row_for(context, record, klass, at: at, sort_at: at)
              rows << row if row
            end
          end

          rows.sort_by { |row| row.fetch(:sort_at) }.reverse.first(limit)
        end
      end
    end
  end
end