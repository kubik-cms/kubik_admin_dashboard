# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module JobErrorFormatter
      module_function

      def summarize(raw_error)
        return "Unknown error" if raw_error.blank?

        text = raw_error.to_s.strip
        return text.truncate(140) unless text.start_with?("{")

        data = JSON.parse(text)
        exception = data["exception_class"].presence || "Error"
        message = extract_message(data["message"])
        "#{exception}: #{message}".squish.truncate(140)
      rescue JSON::ParserError
        text.truncate(140)
      end

      def extract_message(message)
        return "No details" if message.blank?

        message.to_s.lines.map(&:strip).reject(&:blank?).first.to_s.truncate(100)
      end
    end
  end
end