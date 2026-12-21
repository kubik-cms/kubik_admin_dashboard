# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class Base
        attr_reader :id, :title, :width

        def initialize(id:, title:, width: :full)
          @id = id
          @title = title
          @width = width
        end

        def visible?(_context)
          true
        end

        def render(arbre, context); end

        protected

        def panel_class
          width == :half ? "panel__double" : nil
        end

        def render_panel(arbre, &block)
          arbre.instance_exec(self, title, panel_class, &block)
        end
      end
    end
  end
end