# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class Jobs < Base
        TAB_IDS = %w[queued failed scheduled recurring].freeze

        EMPTY_MESSAGES = {
          "queued" => "No jobs are waiting to run. The queue is clear.",
          "failed" => "No failed jobs — recent runs completed without errors.",
          "scheduled" => "No jobs are scheduled for a later time.",
          "recurring" => "No recurring tasks are configured in Solid Queue."
        }.freeze

        TAB_OPTIONS = {
          "recurring" => {
            summary_label: "Schedule",
            created_label: "Last enqueued",
            item_label: "recurring tasks",
            empty_at_label: "Never"
          }
        }.freeze

        def initialize
          super(id: :jobs, title: "Background jobs", width: :full)
        end

        def render(arbre, context)
          widget = self
          stats = ::Kubik::AdminDashboard::JobsStatsCollector.collect
          jobs_path = context.config.jobs_path
          active_tab = active_jobs_tab(context)

          render_panel(arbre) do |_widget, panel_title, _panel_css|
            panel panel_title, class: "kubik-admin-dashboard__panel kubik-admin-dashboard__panel--jobs" do
              div class: "kubik-admin-dashboard__panel-header-actions" do
                link_to "Mission Control",
                         jobs_path,
                         class: "kubik-admin-dashboard__panel-header-link",
                         data: { turbo_frame: "_top" }
              end

              div class: "kubik-admin-dashboard__panel-body" do
                if stats.available
                  div class: "kubik-interface-tabbed",
                      "data-controller" => "kubik-interface-tabbed" do
                    div class: "kubik-interface-tabbed__tabs", role: "tablist" do
                      widget.send(:jobs_tab_button, self, "Queued", "queued", stats.queued_count, active_tab)
                      widget.send(
                        :jobs_tab_button,
                        self,
                        "Failed",
                        "failed",
                        stats.failed_count,
                        active_tab,
                        error: stats.failed_count.positive?
                      )
                      widget.send(:jobs_tab_button, self, "Scheduled", "scheduled", stats.scheduled_count, active_tab)
                      widget.send(:jobs_tab_button, self, "Recurring", "recurring", stats.recurring_count, active_tab)
                    end

                    widget.send(
                      :jobs_tab_pane,
                      self,
                      context,
                      "queued",
                      active_tab,
                      stats.queued_rows,
                      stats.queued_count,
                      jobs_path
                    )
                    widget.send(
                      :jobs_tab_pane,
                      self,
                      context,
                      "failed",
                      active_tab,
                      stats.failed_rows,
                      stats.failed_count,
                      jobs_path
                    )
                    widget.send(
                      :jobs_tab_pane,
                      self,
                      context,
                      "scheduled",
                      active_tab,
                      stats.scheduled_rows,
                      stats.scheduled_count,
                      jobs_path
                    )
                    widget.send(
                      :jobs_tab_pane,
                      self,
                      context,
                      "recurring",
                      active_tab,
                      stats.recurring_rows,
                      stats.recurring_count,
                      jobs_path,
                      **TAB_OPTIONS.fetch("recurring"),
                      view_all_url: widget.send(:recurring_tasks_path, jobs_path)
                    )
                  end
                else
                  div class: "kubik-admin-dashboard__empty kubik-admin-dashboard__empty--prominent" do
                    span "Background job data is not available. Solid Queue must be connected to show queue status here."
                  end
                end
              end
            end
          end
        end

        private

        def active_jobs_tab(context)
          tab = context.request.params["dash_jobs_tab"].to_s
          return tab if tab.in?(TAB_IDS)

          TAB_IDS.find { |id| context.page_for(jobs_pagination_param(id)) > 1 } || "queued"
        end

        def jobs_pagination_param(tab_id)
          "dash_jobs_#{tab_id}_page"
        end

        def recurring_tasks_path(jobs_path)
          "#{jobs_path.to_s.chomp('/')}/recurring_tasks"
        end

        def paginate_tab_rows(rows, context, tab_id)
          ::Kubik::AdminDashboard::ListPagination.paginate(
            rows,
            context,
            param_key: jobs_pagination_param(tab_id)
          )
        end

        def jobs_tab_button(builder, label, tab_id, count, active_tab, error: false)
          builder.instance_eval do
            classes = ["kubik-interface-tabbed__tab"]
            classes << "is-active" if tab_id == active_tab
            count_classes = ["kubik-interface-tabbed__tab-status"]
            count_classes << "kubik-interface-tabbed__tab-status--error" if error

            button type: "button",
                   class: classes.join(" "),
                   role: "tab",
                   "aria-selected": (active_tab == tab_id).to_s,
                   "data-panel-id" => tab_id,
                   "data-kubik-interface-tabbed-target" => "tab",
                   "data-action" => "click->kubik-interface-tabbed#switchTab" do
              span label
              span class: count_classes.join(" ") do
                text_node count.to_s
              end
            end
          end
        end

        def jobs_tab_pane(builder, context, tab_id, active_tab, rows, total_count, jobs_path, **options)
          page = paginate_tab_rows(rows, context, tab_id)
          empty_message = EMPTY_MESSAGES.fetch(tab_id)
          summary_label = options.fetch(:summary_label) { tab_id == "failed" ? "What went wrong" : "Summary" }
          created_label = options.fetch(:created_label, "Created")
          item_label = options.fetch(:item_label, "jobs")
          empty_at_label = options[:empty_at_label]
          view_all_url = options.fetch(:view_all_url, jobs_path)
          page_param = jobs_pagination_param(tab_id)

          builder.instance_eval do
            pane_classes = ["kubik-interface-tabbed__pane"]
            pane_classes << "is-active" if tab_id == active_tab

            div class: pane_classes.join(" "),
                role: "tabpanel",
                "data-panel-id" => tab_id,
                "data-kubik-interface-tabbed-target" => "pane" do
              if page.total.zero?
                div class: "kubik-admin-dashboard__empty kubik-admin-dashboard__empty--prominent kubik-admin-dashboard__empty--compact" do
                  span empty_message
                end
              else
                if total_count > page.total
                  para class: "kubik-admin-dashboard__jobs-list-intro" do
                    text_node "Showing the latest #{page.total} of #{total_count} #{item_label}."
                  end
                end
                table_for page.rows, class: "kubik_table kubik_table--zebra" do
                  column("Job", :class_name)
                  column(summary_label, :detail)
                  column(created_label) do |row|
                    if row.at.present?
                      I18n.l(row.at, format: :short)
                    elsif empty_at_label
                      empty_at_label
                    end
                  end
                  column("Next run") do |row|
                    row.scheduled_at.present? ? I18n.l(row.scheduled_at, format: :short) : "—"
                  end
                end

                div class: "kubik-admin-dashboard__panel-footer" do
                  if page.pages > 1
                    div class: "kubik-admin-dashboard__pagination" do
                      if page.page > 1
                        text_node context.pagination_link(
                          :jobs,
                          "Previous",
                          {
                            page_param => page.page - 1,
                            "dash_jobs_tab" => tab_id
                          }
                        )
                      end
                      span class: "kubik-admin-dashboard__pagination-status" do
                        text_node "Page #{page.page} of #{page.pages} (#{page.total} #{item_label})"
                      end
                      if page.page < page.pages
                        text_node context.pagination_link(
                          :jobs,
                          "Next",
                          {
                            page_param => page.page + 1,
                            "dash_jobs_tab" => tab_id
                          }
                        )
                      end
                    end
                  end

                  span class: "kubik-admin-dashboard__view-all" do
                    text_node link_to(
                      "View all in Mission Control",
                      view_all_url,
                      data: { turbo_frame: "_top" }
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
end