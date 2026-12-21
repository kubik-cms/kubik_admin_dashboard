# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module ListPagination
      Page = Data.define(:rows, :page, :pages, :total, :param_key)

      module_function

      def paginate(rows, context, param_key:)
        max_rows = context.config.list_total_limit
        per_page = context.config.list_page_size
        trimmed = rows.first(max_rows)
        pages = [(trimmed.size.to_f / per_page).ceil, 1].max
        page = context.page_for(param_key)
        page = [[page, pages].min, 1].max
        offset = (page - 1) * per_page

        Page.new(
          rows: trimmed[offset, per_page] || [],
          page: page,
          pages: pages,
          total: trimmed.size,
          param_key: param_key
        )
      end
    end
  end
end