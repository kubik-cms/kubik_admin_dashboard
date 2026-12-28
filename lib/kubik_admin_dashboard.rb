# frozen_string_literal: true

begin
  require "active_admin"
rescue LoadError => e
  raise LoadError, "kubik_admin_dashboard requires activeadmin. Add gem \"activeadmin\" to your Gemfile. (#{e.message})"
end

require "kubik_admin_dashboard/version"

module KubikAdminDashboard
  class Error < StandardError; end

  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Kubik::AdminDashboard::Configuration.new
    end

    def configure
      yield(configuration)
    end

    def ensure_configuration
      configuration
    end
  end
end

require "kubik/admin_dashboard/configuration"
require "kubik/admin_dashboard/context"
require "kubik/admin_dashboard/activity_event"
require "kubik/admin_dashboard/attention_item"
require "kubik/admin_dashboard/record_label"
require "kubik/admin_dashboard/record_paths"
require "kubik/admin_dashboard/publishing_scopes"
require "kubik/admin_dashboard/job_error_formatter"
require "kubik/admin_dashboard/list_pagination"
require "kubik/admin_dashboard/cross_model_rows"
require "kubik/admin_dashboard/jobs_stats"
require "kubik/admin_dashboard/widgets/list_panel"
require "kubik/admin_dashboard/attention/content_checks_source"
require "kubik/admin_dashboard/attention/aggregator"
require "kubik/admin_dashboard/arbre/turbo_frame_tag"
require "kubik/admin_dashboard/turbo_frame"
require "kubik/admin_dashboard/widget_ids"
require "kubik/admin_dashboard/widget_registry"
require "kubik/admin_dashboard/widgets/base"
require "kubik/admin_dashboard/page_renderer"

module KubikAdminDashboard
  class Engine < ::Rails::Engine
    isolate_namespace KubikAdminDashboard

    initializer "kubik_admin_dashboard.assets" do |app|
      %w[stylesheets javascripts].each do |subdir|
        path = root.join("app", "assets", subdir)
        app.config.assets.paths << path.to_s if path.directory?
      end
    end

    initializer "kubik_admin_dashboard.importmap_pin" do |app|
      app.config.after_initialize do
        map = app.config.kubik_importmap if app.config.respond_to?(:kubik_importmap)
        next unless map

        pin = "admin/controllers/kubik_admin_dashboard_controller"
        js = root.join("app/assets/javascripts/#{pin}.js")
        map.pin pin, to: "#{pin}.js" if js.exist?
      end
    end

    initializer "kubik_admin_dashboard.active_admin_load_path" do
      ActiveAdmin.application.load_paths += [root.join("lib", "active_admin").to_s]
    end

    initializer "kubik_admin_dashboard.configuration", before: :load_config_initializers do
      KubikAdminDashboard.ensure_configuration
    end

    initializer "kubik_admin_dashboard.register_built_ins" do
      Kubik::AdminDashboard::WidgetRegistry.register_built_ins!
    end
  end
end