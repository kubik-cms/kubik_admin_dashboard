# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module RecordLabel
      module_function

      def for(record)
        %i[title name label].each do |attr|
          next unless record.respond_to?(attr)

          value = record.public_send(attr)
          return value.to_s if value.present?
        end

        "#{record.class.model_name.human} ##{record.id}"
      end

      def type_label(klass)
        klass.model_name.human
      end
    end
  end
end