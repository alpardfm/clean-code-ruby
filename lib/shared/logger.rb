# frozen_string_literal: true

module CleanCode
  module Shared
    # Logger contract (duck typing): responds to info, error, warn.
    # Open/Closed: swap for Ruby Logger or any gem without modifying consumers.

    class AppLogger
      def initialize(prefix)
        @prefix = prefix
      end

      def info(message)
        log('INFO', message)
      end

      def error(message)
        log('ERROR', message)
      end

      def warn(message)
        log('WARN', message)
      end

      private

      def log(level, message)
        timestamp = Time.now.strftime('%Y-%m-%d %H:%M:%S')
        puts "[#{@prefix}] #{timestamp} #{level}: #{message}"
      end
    end
  end
end
