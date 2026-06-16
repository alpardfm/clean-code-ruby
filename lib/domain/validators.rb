# frozen_string_literal: true

module CleanCode
  module Domain
    # Validation module. Each method does one thing only: validation.
    # Module methods — no unnecessary class, idiomatic Ruby.
    module Validators
      # Validate create request. Single responsibility.
      # @raise [ValidationError]
      def self.validate_create(title:, **)
        raise ValidationError, 'Task title cannot be empty' if title.nil? || title.strip.empty?
      end

      # Validate update request. Single responsibility.
      # @raise [ValidationError]
      def self.validate_update(title:, status:, **)
        raise ValidationError, 'Task title cannot be empty' if title.nil? || title.strip.empty?
        raise ValidationError, "Invalid task status: #{status}" unless TaskStatus.valid?(status)
      end
    end
  end
end
