# frozen_string_literal: true

module Kubik
  module AdminDashboard
    ActivityEvent = Data.define(:at, :label, :url, :actor_name)

    # Implement #recent(limit:) on a configured class or callable to supply events.
    module NullActivityFeed
      module_function

      def recent(limit:)
        []
      end
    end
  end
end