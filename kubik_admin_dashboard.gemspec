# frozen_string_literal: true

require_relative "lib/kubik_admin_dashboard/version"

Gem::Specification.new do |s|
  s.name = "kubik_admin_dashboard"
  s.version = KubikAdminDashboard::VERSION
  s.authors = ["Kubik CMS"]
  s.email = ["dev@kubik.cms"]

  s.summary = "ActiveAdmin dashboard widgets for Kubik CMS"
  s.description = "Composable read-only dashboard panels for Kubik admin: attention queues, publishing snapshots, media, and jobs."
  s.homepage = "https://github.com/kubik-cms/kubik_admin_dashboard"
  s.license = "MIT"
  s.required_ruby_version = ">= 3.2"

  s.files = Dir.chdir(__dir__) { Dir.glob("{app,lib,MIT-LICENSE,README.md,CHANGELOG.md,Rakefile}/**/*", File::FNM_DOTMATCH) }
  s.require_paths = ["lib"]

  s.add_dependency "activeadmin", ">= 3.2", "< 4.0"
  s.add_dependency "rails", ">= 7.1"
end