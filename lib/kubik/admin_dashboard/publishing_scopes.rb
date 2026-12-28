# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module PublishingScopes
      module_function

      def excluding_templates(klass, scope)
        if klass.respond_to?(:kubik_scope_excluding_content_templates)
          klass.kubik_scope_excluding_content_templates(scope)
        elsif klass.column_names.include?("content_template")
          scope.where(content_template: false)
        else
          scope
        end
      end

      def publishable?(klass)
        klass.respond_to?(:kubik_publishable_opts) && klass.kubik_publishable_opts.present?
      end

      def attention_eligible?(record, include_drafts: false)
        return false if content_template?(record)
        return true if record.published?

        return false if include_drafts

        scheduled?(record)
      end

      def scheduled?(record)
        return false unless publishable?(record.class)

        opts = record.class.kubik_publishable_opts
        return false unless opts
        return false if opts[:column_type] == :boolean

        column = opts[:column]
        value = record.read_attribute(column)
        value.present? && value > Time.current
      end

      def content_template?(record)
        record.respond_to?(:content_template?) && record.content_template?
      end

      def scheduled_scope(klass)
        return klass.none unless publishable?(klass)

        opts = klass.kubik_publishable_opts
        return klass.none if opts[:column_type] == :boolean

        column = opts[:column]
        excluding_templates(klass, klass.all)
          .where.not(column => nil)
          .where(column => Time.current..)
          .order(column => :asc)
      end

      def recently_created_scope(klass)
        excluding_templates(klass, klass.all).order(created_at: :desc)
      end
    end
  end
end