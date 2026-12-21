# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      module ListPanel
        def panel_css_classes
          ["kubik-admin-dashboard__panel", panel_class].compact.join(" ")
        end

        def paginated_rows(rows, context)
          ::Kubik::AdminDashboard::ListPagination.paginate(
            rows,
            context,
            param_key: pagination_param_key
          )
        end

        def pagination_param_key
          "dash_#{id}_page"
        end

        def render_list_panel(
          arbre,
          context,
          rows:,
          empty_message:,
          view_all_url: nil,
          view_all_label: "View all",
          &block
        )
          widget = self
          page = paginated_rows(rows, context)
          css = panel_css_classes

          render_panel(arbre) do |_widget, panel_title, _panel_css|
            panel panel_title, class: css do
              if view_all_url.present?
                div class: "kubik-admin-dashboard__panel-header-actions" do
                  link_to view_all_label,
                          view_all_url,
                          class: "kubik-admin-dashboard__panel-header-link",
                          data: { turbo_frame: "_top" }
                end
              end

              div class: "kubik-admin-dashboard__panel-body" do
                if page.total.zero?
                  div class: "kubik-admin-dashboard__empty kubik-admin-dashboard__empty--prominent" do
                    span empty_message
                  end
                else
                  instance_exec(page.rows, &block)
                  widget.render_pagination_footer(self, page, context)
                end
              end
            end
          end
        end

        def render_pagination_footer(builder, page, context)
          return if page.pages <= 1

          widget_id = id
          builder.instance_eval do
            div class: "kubik-admin-dashboard__panel-footer" do
              div class: "kubik-admin-dashboard__pagination" do
                if page.page > 1
                  text_node context.pagination_link(
                    widget_id,
                    "Previous",
                    { page.param_key => page.page - 1 }
                  )
                end
                span class: "kubik-admin-dashboard__pagination-status" do
                  text_node "Page #{page.page} of #{page.pages}"
                end
                if page.page < page.pages
                  text_node context.pagination_link(
                    widget_id,
                    "Next",
                    { page.param_key => page.page + 1 }
                  )
                end
              end
            end
          end
        end
      end
    end
  end
end