# frozen_string_literal: true

module Kubik
  module AdminDashboard
    class Context
      attr_reader :admin_user, :helpers, :request, :ability

      def initialize(admin_user:, helpers:, request:, ability: nil)
        @admin_user = admin_user
        @helpers = helpers
        @request = request
        @ability = ability
      end

      def host
        request.base_url
      end

      def config
        KubikAdminDashboard.configuration
      end

      def row_limit
        config.list_total_limit
      end

      def page_for(key)
        value = request.params[key].to_i
        value.positive? ? value : 1
      end

      def dashboard_path(overrides = {})
        params_hash = request.query_parameters.merge(overrides.stringify_keys)
        helpers.admin_dashboard_path(params_hash)
      end

      def pagination_link(widget_id, label, query_overrides, **html_options)
        url = dashboard_path(query_overrides)
        data = TurboFrame.pagination_link_data(widget_id).merge(html_options.delete(:data) || {})
        css_class = ["kubik-admin-dashboard__pagination-link", html_options.delete(:class)].compact.join(" ")
        helpers.link_to(label, url, html_options.merge(class: css_class, data: data))
      end

      def can?(action, subject)
        return true if ability.nil?

        ability.can?(action, subject)
      end

      def read_scope(klass)
        return klass.none unless can?(:read, klass)

        klass.all
      end
    end
  end
end