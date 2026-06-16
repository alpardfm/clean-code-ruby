# frozen_string_literal: true

module CleanCode
  module Service
    # Business logic for tasks.
    #
    # Single Responsibility: orchestrates business rules, delegates persistence.
    # Dependency Inversion: receives repository and logger via constructor (duck typing).
    class TaskService
      # Accept dependencies from outside — Dependency Injection.
      def initialize(repository:, logger:)
        @repository = repository
        @logger = logger
      end

      # Validate input and create a new task.
      # Each method does one thing at one level of abstraction.
      def create_task(title:, description: '')
        Domain::Validators.validate_create(title: title)

        task = Domain.create_task_entity(title: title, description: description)
        @repository.create(task)

        @logger.info("Task created: id=#{task.id} title=#{task.title}")
        task
      end

      # Retrieve a single task — does one thing.
      def get_task_by_id(id)
        @repository.find_by_id(id)
      end

      # Retrieve all tasks.
      def get_all_tasks
        @repository.find_all
      end

      # Validate input, then update.
      # Creates a NEW frozen struct — no mutation of original, avoids side effects.
      def update_task(id, title:, description:, status:)
        Domain::Validators.validate_update(title: title, status: status)

        existing = @repository.find_by_id(id)

        # Create new Task — Struct is frozen, cannot mutate.
        updated = Domain::Task.new(
          id: existing.id,
          title: title,
          description: description,
          status: status,
          created_at: existing.created_at,
          updated_at: Time.now.iso8601
        )

        @repository.update(updated)
        @logger.info("Task updated: id=#{id}")
        updated
      end

      # Remove a task by ID.
      def delete_task(id)
        @repository.delete(id)
        @logger.info("Task deleted: id=#{id}")
      end
    end
  end
end
