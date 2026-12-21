# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module TurboFrame
      FRAME_CLASS = "kubik-admin-dashboard__widget-frame"

      module_function

      def frame_id_for(widget_id)
        "dashboard_widget_#{widget_id}"
      end

      def pagination_link_data(widget_id)
        {
          # Host uses a Stimulus controller for frame swaps (Active Admin sets data-turbo="false").
          turbo: false,
          turbo_frame: frame_id_for(widget_id),
          turbo_action: "advance"
        }
      end

      def wrap(arbre, widget_id, &block)
        arbre.insert_tag(
          ::Arbre::HTML::TurboFrameTag,
          id: frame_id_for(widget_id),
          class: FRAME_CLASS,
          &block
        )
      end
    end
  end
end