# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module CrossModelRows
      module_function

      def row_for(context, record, klass, at:, sort_at: at)
        url = RecordPaths.admin_path(record, context.helpers)
        return nil if url.blank?

        {
          label: RecordLabel.for(record),
          type_label: RecordLabel.type_label(klass),
          url: url,
          at: at,
          sort_at: sort_at
        }
      end
    end
  end
end
