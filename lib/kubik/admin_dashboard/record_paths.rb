# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module RecordPaths
      module_function

      def admin_path(record, helpers)
        route_key = record.model_name.singular_route_key
        named = :"admin_#{route_key}_path"

        url_helpers_candidates(helpers).each do |url_helpers|
          next unless url_helpers.respond_to?(named)

          return url_helpers.public_send(named, record)
        rescue StandardError
          next
        end

        nil
      end

      def admin_index_path(klass, helpers)
        route_key = klass.model_name.route_key
        named = :"admin_#{route_key}_path"

        url_helpers_candidates(helpers).each do |url_helpers|
          next unless url_helpers.respond_to?(named)

          return url_helpers.public_send(named)
        rescue StandardError
          next
        end

        nil
      end

      def url_helpers_candidates(helpers)
        [helpers, Rails.application.routes.url_helpers].uniq
      end
    end
  end
end