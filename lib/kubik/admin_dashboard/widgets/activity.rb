# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class Activity < Base
        include ListPanel

        def initialize
          super(id: :activity, title: "Recent activity", width: :half)
        end

        def render(arbre, context)
          events = activity_events(context)
          empty_message =
            if context.config.activity_feed.nil?
              "Activity feed not configured yet."
            else
              "No recent activity."
            end

          render_list_panel(
            arbre,
            context,
            rows: Array(events),
            empty_message: empty_message
          ) do |rows|
            table_for rows, class: "kubik_table kubik_table--zebra" do
              column("When") { |event| event.at && I18n.l(event.at, format: :short) }
              column("Event") { |event| link_to event.label, event.url }
              column("By") { |event| event.actor_name.presence || "—" }
            end
          end
        end

        private

        def activity_events(context)
          feed = context.config.activity_feed
          return [] if feed.nil?

          if feed.respond_to?(:recent)
            feed.recent(limit: context.config.list_total_limit)
          elsif feed.respond_to?(:call)
            feed.call(context, limit: context.config.list_total_limit)
          else
            []
          end
        end
      end
    end
  end
end