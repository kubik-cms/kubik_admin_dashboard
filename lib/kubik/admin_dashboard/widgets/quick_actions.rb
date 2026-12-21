# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class QuickActions < Base
        def initialize
          super(id: :quick_actions, title: "", width: :full)
        end

        def visible?(context)
          context.config.quick_actions.any? { |action| action_visible?(action, context) }
        end

        def render(arbre, context)
          links = context.config.quick_actions.filter_map { |action| action_link(action, context) }

          arbre.instance_exec(links) do |action_links|
            div class: "kubik-admin-dashboard__quick-actions-bar" do
              action_links.each do |link|
                css = "button kubik-admin-dashboard__quick-action"
                if link[:method] == :get
                  text_node link_to(link[:label], link[:url], class: css)
                else
                  text_node button_to(link[:label], link[:url], method: link[:method], class: css)
                end
              end
            end
          end
        end

        private

        def action_link(action, context)
          return unless action_visible?(action, context)

          label = action[:label] || action["label"]
          label = label.sub(/\ANew\s+/i, "Add ")

          {
            label: label,
            url: resolve_url(action, context),
            method: (action[:method] || action["method"] || :get).to_sym
          }
        end

        def action_visible?(action, context)
          predicate = action[:if] || action["if"]
          return predicate.call(context) if predicate.respond_to?(:call)

          subject = action[:authorize] || action["authorize"]
          return true if subject.nil?

          subject = subject.constantize if subject.is_a?(String)
          action_name = (action[:authorize_action] || action["authorize_action"] || :manage).to_sym
          context.can?(action_name, subject)
        rescue StandardError
          false
        end

        def resolve_url(action, context)
          raw = action[:url] || action["url"]
          return raw.call(context) if raw.respond_to?(:call)

          raw
        end
      end
    end
  end
end