# frozen_string_literal: true

module Kubik
  module AdminDashboard
    class PageRenderer
      MIDDLE_WIDGETS = %i[attention activity scheduled recently_created].freeze

      def initialize(arbre, context)
        @arbre = arbre
        @context = context
      end

      def render
        renderer = self

        @arbre.instance_eval do
          div class: "kubik-admin-dashboard",
              "data-controller" => "kubik-admin-dashboard" do
            renderer.send(:render_widget_row, %i[quick_actions])

            div class: "kubik-admin-dashboard__panel-grid" do
              renderer.send(:render_widget_row, MIDDLE_WIDGETS)
            end

            renderer.send(:render_widget_row, %i[recent_media jobs])
          end
        end
      end

      private

      def render_widget_row(ids)
        ids.each do |widget_id|
          widget = WidgetRegistry[widget_id]
          next unless widget
          next unless widget.visible?(@context)

          TurboFrame.wrap(@arbre, widget_id) do
            widget.render(@arbre, @context)
          end
        end
      end
    end
  end
end