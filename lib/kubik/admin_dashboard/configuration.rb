# frozen_string_literal: true

module Kubik
  module AdminDashboard
    class Configuration
      attr_accessor :content_resource_classes,
                    :activity_feed,
                    :quick_actions,
                    :attention_sources,
                    :row_limit,
                    :cache_widgets,
                    :cache_ttl,
                    :attention_include_drafts,
                    :jobs_path,
                    :widget_order,
                    :list_total_limit,
                    :list_page_size

      def initialize
        @content_resource_classes = []
        @quick_actions = []
        @attention_sources = []
        @row_limit = 10
        @list_total_limit = 20
        @list_page_size = 5
        @cache_widgets = false
        @cache_ttl = 5.minutes
        @attention_include_drafts = false
        @jobs_path = "/admin/jobs"
        @widget_order = %i[
          quick_actions
          attention
          activity
          scheduled
          recently_created
          recent_media
          jobs
        ]
      end

      def register_attention_source(source)
        @attention_sources << source
      end

      # Replace a built-in widget (same +id+) or register a new slot. Last call wins.
      def replace_widget(id, widget)
        WidgetRegistry.override(id, widget)
      end
      alias_method :register_widget, :replace_widget

      def disable_widget(id)
        WidgetRegistry.disable(id)
      end

      def enable_widget(id)
        WidgetRegistry.enable(id)
      end

      # Append a custom widget to the layout (does not replace a built-in unless ids collide).
      def add_widget(widget, after: nil)
        replace_widget(widget.id, widget)
        return if widget_order.include?(widget.id)

        if after
          index = widget_order.index(after.to_sym)
          if index
            widget_order.insert(index + 1, widget.id)
            return
          end
        end
        widget_order << widget.id
      end

      def resolved_content_resource_classes
        return content_resource_classes.map(&:constantize) if content_resource_classes.present?

        if defined?(KubikMetatagable) &&
           KubikMetatagable.configuration.respond_to?(:content_checks_classes)
          KubikMetatagable.configuration.content_checks_classes.map(&:constantize)
        else
          []
        end
      rescue NameError
        []
      end
    end
  end
end