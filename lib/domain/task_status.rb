# frozen_string_literal: true

module CleanCode
  module Domain
    # Task status constants. Searchable, meaningful — no magic strings.
    # Module as namespace for constants — idiomatic Ruby.
    module TaskStatus
      PENDING = 'pending'
      IN_PROGRESS = 'in_progress'
      COMPLETED = 'completed'

      ALL = [PENDING, IN_PROGRESS, COMPLETED].freeze

      # Check if a string is a valid status.
      # Encapsulates conditional logic — avoids negative conditionals.
      def self.valid?(status)
        ALL.include?(status)
      end
    end
  end
end
