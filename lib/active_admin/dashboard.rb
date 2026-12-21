# frozen_string_literal: true

ActiveAdmin.register_page "Dashboard" do
  menu priority: 1, label: proc { I18n.t("active_admin.dashboard", default: "Dashboard") }

  content title: proc { I18n.t("active_admin.dashboard", default: "Dashboard") } do
    context = Kubik::AdminDashboard::Context.new(
      admin_user: current_active_admin_user,
      helpers: helpers,
      request: request,
      ability: respond_to?(:current_ability) ? current_ability : nil
    )

    Kubik::AdminDashboard::PageRenderer.new(self, context).render
  end
end