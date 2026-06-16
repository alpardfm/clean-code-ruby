# frozen_string_literal: true

module CleanCode
  # Application configuration.
  #
  # Uses meaningful, pronounceable names — not abbreviations.
  # Single Responsibility: only handles configuration loading.
  # Immutable (frozen) — no side effects possible.
  class Config
    # Searchable, meaningful constant — no magic numbers.
    DEFAULT_PORT = 8080

    attr_reader :port

    def initialize(port:)
      @port = port
      freeze
    end

    # Load configuration from environment with sensible defaults.
    # Default values defined in one place.
    def self.load
      port = ENV.fetch('APP_PORT', DEFAULT_PORT).to_i
      new(port: port)
    end
  end
end
