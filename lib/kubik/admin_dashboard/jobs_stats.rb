# frozen_string_literal: true

module Kubik
  module AdminDashboard
    JobRow = Data.define(:class_name, :detail, :at, :scheduled_at)

    JobsStats = Data.define(
      :queued_count,
      :failed_count,
      :scheduled_count,
      :queued_rows,
      :failed_rows,
      :scheduled_rows,
      :available
    )

    module JobsStatsCollector
      module_function

      def collect(limit: nil)
        limit ||= KubikAdminDashboard.configuration.list_total_limit
        return unavailable unless solid_queue?

        queued_scope = SolidQueue::Job
                       .where(finished_at: nil)
                       .where.missing(:failed_execution)
                       .where("scheduled_at IS NULL OR scheduled_at <= ?", Time.current)

        scheduled_scope = SolidQueue::Job
                          .where(finished_at: nil)
                          .where("scheduled_at > ?", Time.current)

        failed_scope = SolidQueue::Job.failed.includes(:failed_execution)

        JobsStats.new(
          queued_count: queued_scope.count,
          failed_count: failed_scope.count,
          scheduled_count: scheduled_scope.count,
          queued_rows: map_queued(queued_scope.order(created_at: :desc).limit(limit)),
          failed_rows: map_failed(failed_scope.order(updated_at: :desc).limit(limit)),
          scheduled_rows: map_scheduled(scheduled_scope.order(scheduled_at: :asc).limit(limit)),
          available: true
        )
      end

      def map_queued(jobs)
        jobs.map do |job|
          JobRow.new(
            class_name: job.class_name,
            detail: "Waiting to run — entered the queue at #{format_time(job.created_at)}",
            at: job.created_at,
            scheduled_at: job.scheduled_at
          )
        end
      end

      def map_failed(jobs)
        jobs.map do |job|
          JobRow.new(
            class_name: job.class_name,
            detail: "Failed: #{JobErrorFormatter.summarize(job.failed_execution&.error)}",
            at: job.updated_at,
            scheduled_at: job.scheduled_at
          )
        end
      end

      def map_scheduled(jobs)
        jobs.map do |job|
          JobRow.new(
            class_name: job.class_name,
            detail: "Runs at #{format_time(job.scheduled_at)}",
            at: job.created_at,
            scheduled_at: job.scheduled_at
          )
        end
      end

      def format_time(time)
        return "—" if time.blank?

        I18n.l(time, format: :short)
      end

      def solid_queue?
        defined?(SolidQueue::Job) && SolidQueue::Job.table_exists?
      rescue StandardError
        false
      end

      def unavailable
        JobsStats.new(
          queued_count: 0,
          failed_count: 0,
          scheduled_count: 0,
          queued_rows: [],
          failed_rows: [],
          scheduled_rows: [],
          available: false
        )
      end
    end
  end
end