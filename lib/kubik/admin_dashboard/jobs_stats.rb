# frozen_string_literal: true

module Kubik
  module AdminDashboard
    JobRow = Data.define(:class_name, :detail, :at, :scheduled_at)

    JobsStats = Data.define(
      :queued_count,
      :failed_count,
      :scheduled_count,
      :recurring_count,
      :queued_rows,
      :failed_rows,
      :scheduled_rows,
      :recurring_rows,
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

        recurring_count = 0
        recurring_rows = []
        if solid_queue_recurring_tasks?
          recurring_scope = SolidQueue::RecurringTask.order(:key)
          recurring_count = recurring_scope.count
          recurring_rows = map_recurring(recurring_scope.limit(limit))
        end

        JobsStats.new(
          queued_count: queued_scope.count,
          failed_count: failed_scope.count,
          scheduled_count: scheduled_scope.count,
          recurring_count: recurring_count,
          queued_rows: map_queued(queued_scope.order(created_at: :desc).limit(limit)),
          failed_rows: map_failed(failed_scope.order(updated_at: :desc).limit(limit)),
          scheduled_rows: map_scheduled(scheduled_scope.order(scheduled_at: :asc).limit(limit)),
          recurring_rows: recurring_rows,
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

      def map_recurring(tasks)
        task_keys = tasks.map(&:key)
        last_enqueued_at =
          if task_keys.empty?
            {}
          else
            SolidQueue::RecurringExecution.where(task_key: task_keys).group(:task_key).maximum(:run_at)
          end

        tasks.map do |task|
          JobRow.new(
            class_name: recurring_task_label(task),
            detail: recurring_task_detail(task),
            at: last_enqueued_at[task.key],
            scheduled_at: recurring_task_next_time(task)
          )
        end
      end

      def recurring_task_label(task)
        task.class_name.presence || task.command.presence || task.key
      end

      def recurring_task_detail(task)
        parts = [task.schedule]
        parts << task.description if task.description.present?
        if task.arguments.present?
          parts << "Args: #{task.arguments.map(&:inspect).join(', ')}"
        end
        parts << "Queue: #{task.queue_name}" if task.queue_name.present?
        parts << "Key: #{task.key}" if task.key.present? && task.class_name.present?
        parts.join(" — ")
      end

      def recurring_task_next_time(task)
        task.next_time
      rescue StandardError
        nil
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

      def solid_queue_recurring_tasks?
        defined?(SolidQueue::RecurringTask) && SolidQueue::RecurringTask.table_exists?
      rescue StandardError
        false
      end

      def unavailable
        JobsStats.new(
          queued_count: 0,
          failed_count: 0,
          scheduled_count: 0,
          recurring_count: 0,
          queued_rows: [],
          failed_rows: [],
          scheduled_rows: [],
          recurring_rows: [],
          available: false
        )
      end
    end
  end
end