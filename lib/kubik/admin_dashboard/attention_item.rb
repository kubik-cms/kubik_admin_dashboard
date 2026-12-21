# frozen_string_literal: true

module Kubik
  module AdminDashboard
    AttentionItem = Data.define(:label, :type_label, :reason, :severity, :url, :at)
  end
end