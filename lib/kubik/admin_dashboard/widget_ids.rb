# frozen_string_literal: true

module Kubik
  module AdminDashboard
    # Stable slot IDs for dashboard widgets. Kubik gems override a built-in slot by
    # registering a widget with the same +id+.
    module WidgetIds
      QUICK_ACTIONS = :quick_actions
      JOBS = :jobs
      ATTENTION = :attention
      ACTIVITY = :activity
      RECENT_MEDIA = :recent_media

      BUILT_IN = [
        QUICK_ACTIONS,
        JOBS,
        ATTENTION,
        ACTIVITY,
        RECENT_MEDIA
      ].freeze
    end
  end
end