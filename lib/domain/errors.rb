# frozen_string_literal: true

module CleanCode
  module Domain
    # Domain errors: explicit, typed, and testable.
    # Custom exception classes — proper "is-a" inheritance.

    class TaskNotFoundError < StandardError
      def initialize(task_id)
        super("Task not found: #{task_id}")
      end
    end

    class ValidationError < StandardError; end
  end
end
