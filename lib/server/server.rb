# frozen_string_literal: true

require 'webrick'

module CleanCode
  module Server
    # HTTP server with routing.
    # Single Responsibility: manages HTTP lifecycle only.
    # Dependency Injection: receives handler and logger from outside.
    class AppServer
      def initialize(port:, task_handler:, logger:)
        @port = port
        @task_handler = task_handler
        @logger = logger
      end

      def start
        server = WEBrick::HTTPServer.new(Port: @port, Logger: WEBrick::Log.new('/dev/null'))

        server.mount_proc('/health') { |_req, res| handle_health(res) }
        server.mount_proc('/tasks') { |req, res| route_tasks(req, res) }
        server.mount_proc('/') { |req, res| route_request(req, res) }

        # Graceful shutdown on signals
        %w[INT TERM].each { |sig| trap(sig) { server.shutdown } }

        @logger.info("Server starting on port #{@port}")
        server.start
      end

      private

      # Route requests — does one thing: routing.
      def route_request(request, response)
        path = request.path

        if path.match?(%r{^/tasks/.+$})
          task_id = path.sub('/tasks/', '')
          @task_handler.handle_task_by_id(request, response, task_id)
        else
          response.status = 404
          response['Content-Type'] = 'application/json'
          response.body = '{"error":"Not found"}'
        end
      end

      def route_tasks(request, response)
        if request.path == '/tasks'
          @task_handler.handle_tasks(request, response)
        else
          task_id = request.path.sub('/tasks/', '')
          @task_handler.handle_task_by_id(request, response, task_id)
        end
      end

      # Simple health check — function does one thing.
      def handle_health(response)
        response.status = 200
        response['Content-Type'] = 'application/json'
        response.body = '{"status":"healthy"}'
      end
    end
  end
end
