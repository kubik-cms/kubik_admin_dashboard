# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module RecordPaths
      module_function

      def admin_path(record, helpers)
        helpers.polymorphic_path([:admin, record])
      rescue StandardError
        route_key = record.model_name.singular_route_key
        helper = "admin_#{route_key}_path"
        return helpers.public_send(helper, record) if helpers.respond_to?(helper)

        nil
      end

      def admin_index_path(klass, helpers)
        helpers.polymorphic_path([:admin, klass])
      rescue StandardError
        route_key = klass.model_name.route_key
        helper = "admin_#{route_key}_path"
        helpers.public_send(helper) if helpers.respond_to?(helper)
      end
    end
  end
end