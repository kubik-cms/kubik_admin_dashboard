# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class Attention < Base
        include ListPanel

        def initialize
          super(id: :attention, title: "Needs attention", width: :half)
        end

        def render(arbre, context)
          items = ::Kubik::AdminDashboard::Attention::Aggregator.items(
            context,
            limit: context.config.list_total_limit
          )

          render_list_panel(
            arbre,
            context,
            rows: items,
            empty_message: "Nothing flagged right now."
          ) do |rows|
            table_for rows, class: "kubik_table kubik_table--zebra" do
              column("Item") { |row| link_to row.label, row.url }
              column("Type", :type_label)
              column("Issue", :reason)
              column("Status") do |row|
                css =
                  case row.severity.to_sym
                  when :red then "error"
                  when :amber then "warning"
                  else "no"
                  end
                status_tag(row.severity.to_s, class: css)
              end
            end
          end
        end
      end
    end
  end
end