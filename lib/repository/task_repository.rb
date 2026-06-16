# frozen_string_literal: true

module CleanCode
  module Repository
    # Task persistence contract (duck typing).
    #
    # Ruby uses duck typing — no explicit interface keyword needed.
    # This module documents the expected API for any repository implementation.
    # Interface Segregation: consumers depend only on methods they call.
    # Dependency Inversion: service depends on this contract.
    #
    # Expected methods:
    #   create(task) -> void
    #   find_by_id(id) -> Task
    #   find_all -> [Task]
    #   update(task) -> void
    #   delete(id) -> void

    # In-memory implementation.
    # Open/Closed: add PostgresTaskRepository without modifying service.
    # Liskov Substitution: any object responding to the same methods works.
    class InMemoryTaskRepository
      def initialize
        @tasks = {}
        @mutex = Mutex.new
      end

      # Store a new task. Thread-safe.
      def create(task)
        @mutex.synchronize { @tasks[task.id] = task }
      end

      # Retrieve a task by ID.
      # Raises domain error when not found — explicit, never ignored.
      def find_by_id(id)
        @mutex.synchronize do
          @tasks.fetch(id) { raise Domain::TaskNotFoundError, id }
        end
      end

      # Return all tasks as a new array — no shared mutable state exposed.
      def find_all
        @mutex.synchronize { @tasks.values.dup }
      end

      # Replace an existing task. Raises if not found.
      def update(task)
        @mutex.synchronize do
          raise Domain::TaskNotFoundError, task.id unless @tasks.key?(task.id)
          @tasks[task.id] = task
        end
      end

      # Remove a task by ID. Raises if not found.
      def delete(id)
        @mutex.synchronize do
          raise Domain::TaskNotFoundError, id unless @tasks.key?(id)
          @tasks.delete(id)
        end
      end
    end
  end
end
