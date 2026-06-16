# frozen_string_literal: true

require 'securerandom'
require 'time'

module CleanCode
  module Domain
    # Task entity. Immutable (frozen after creation) — no side effects.
    # Uses Struct for concise, clear field definition.
    # Field names are clear — no redundant prefixes like task_title.
    Task = Struct.new(:id, :title, :description, :status, :created_at, :updated_at, keyword_init: true) do
      def initialize(**)
        super
        freeze
      end

      def to_h
        {
          id: id,
          title: title,
          description: description,
          status: status,
          created_at: created_at,
          updated_at: updated_at
        }
      end
    end

    # Create a new Task entity. Pure function — no side effects.
    # Module method — no unnecessary class wrapper.
    def self.create_task_entity(title:, description: '')
      now = Time.now.iso8601

      Task.new(
        id: generate_id,
        title: title,
        description: description,
        status: TaskStatus::PENDING,
        created_at: now,
        updated_at: now
      )
    end

    # Generate a unique identifier.
    # Extracted as a separate method — single responsibility.
    def self.generate_id
      SecureRandom.uuid
    end
    private_class_method :generate_id
  end
end
