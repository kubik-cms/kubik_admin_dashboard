# frozen_string_literal: true

module Kubik
  module AdminDashboard
    class WidgetRegistry
      class << self
        def reset!
          @defaults = {}
          @overrides = {}
          @disabled = Set.new
          @built_ins_registered = false
        end

        # Replace the built-in implementation for +id+ (or register a custom slot).
        def override(id, widget)
          id = id.to_sym
          widget = coerce_widget(id, widget)
          @overrides ||= {}
          @overrides[id] = widget
        end

        def disable(id)
          (@disabled ||= Set.new) << id.to_sym
        end

        def enable(id)
          @disabled&.delete(id.to_sym)
        end

        def disabled?(id)
          (@disabled ||= Set.new).include?(id.to_sym)
        end

        def [](id)
          resolve(id.to_sym)
        end

        def ordered(ids)
          ids.filter_map { |id| resolve(id.to_sym) }
        end

        def widgets
          register_built_ins! unless @built_ins_registered
          WidgetIds::BUILT_IN.index_with { |id| resolve(id) }.merge(@overrides || {})
        end

        def resolve(id)
          register_built_ins! unless @built_ins_registered
          return nil if disabled?(id)

          override = (@overrides || {})[id]
          return override if override

          (@defaults || {})[id]
        end

        def register_built_ins!
          return if @built_ins_registered

          require "kubik/admin_dashboard/widgets/quick_actions"
          require "kubik/admin_dashboard/widgets/jobs"
          require "kubik/admin_dashboard/widgets/attention"
          require "kubik/admin_dashboard/widgets/activity"
          require "kubik/admin_dashboard/widgets/scheduled_publishes"
          require "kubik/admin_dashboard/widgets/recently_created"
          require "kubik/admin_dashboard/widgets/recent_media"

          @defaults = {
            WidgetIds::QUICK_ACTIONS => Widgets::QuickActions.new,
            WidgetIds::JOBS => Widgets::Jobs.new,
            WidgetIds::ATTENTION => Widgets::Attention.new,
            WidgetIds::ACTIVITY => Widgets::Activity.new,
            WidgetIds::SCHEDULED => Widgets::ScheduledPublishes.new,
            WidgetIds::RECENTLY_CREATED => Widgets::RecentlyCreated.new,
            WidgetIds::RECENT_MEDIA => Widgets::RecentMedia.new
          }

          @built_ins_registered = true
        end

        private

        def coerce_widget(id, widget)
          return widget if widget.is_a?(Widgets::Base)
          return widget.new if widget.is_a?(Class) && widget < Widgets::Base

          raise ArgumentError, "dashboard widget for #{id.inspect} must be a #{Widgets::Base} instance or subclass"
        end
      end
    end
  end
end