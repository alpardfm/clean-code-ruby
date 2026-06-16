# frozen_string_literal: true

require 'json'

module CleanCode
  module Handler
    # HTTP handler for task operations.
    #
    # Single Responsibility: only HTTP concerns (decode request, encode response).
    # Business logic delegated to service layer.
    class TaskHandler
      def initialize(task_service:)
        @task_service = task_service
      end

      # Route /tasks requests. No flags — separate methods per verb.
      def handle_tasks(request, response)
        case request.request_method
        when 'GET' then get_all_tasks(response)
        when 'POST' then create_task(request, response)
        else respond_error(response, 405, 'Method not allowed')
        end
      end

      # Route /tasks/{id} requests.
      def handle_task_by_id(request, response, task_id)
        case request.request_method
        when 'GET' then get_task_by_id(response, task_id)
        when 'PUT' then update_task(request, response, task_id)
        when 'DELETE' then delete_task(response, task_id)
        else respond_error(response, 405, 'Method not allowed')
        end
      end

      private

      # --- Each handler does one thing only ---

      def create_task(request, response)
        body = parse_body(request)
        return respond_error(response, 400, 'Invalid request body') unless body

        task = @task_service.create_task(
          title: body['title'] || '',
          description: body['description'] || ''
        )
        respond_success(response, 201, task.to_h)
      rescue Domain::ValidationError, Domain::TaskNotFoundError => e
        handle_service_error(response, e)
      end

      def get_all_tasks(response)
        tasks = @task_service.get_all_tasks
        respond_success(response, 200, tasks.map(&:to_h))
      end

      def get_task_by_id(response, task_id)
        task = @task_service.get_task_by_id(task_id)
        respond_success(response, 200, task.to_h)
      rescue Domain::TaskNotFoundError => e
        handle_service_error(response, e)
      end

      def update_task(request, response, task_id)
        body = parse_body(request)
        return respond_error(response, 400, 'Invalid request body') unless body

        task = @task_service.update_task(
          task_id,
          title: body['title'] || '',
          description: body['description'] || '',
          status: body['status'] || ''
        )
        respond_success(response, 200, task.to_h)
      rescue Domain::ValidationError, Domain::TaskNotFoundError => e
        handle_service_error(response, e)
      end

      def delete_task(response, task_id)
        @task_service.delete_task(task_id)
        respond_success(response, 204, nil)
      rescue Domain::TaskNotFoundError => e
        handle_service_error(response, e)
      end

      # --- Helper methods (kept close to callers) ---

      # Parse JSON body. Single responsibility.
      def parse_body(request)
        JSON.parse(request.body)
      rescue JSON::ParserError, TypeError
        nil
      end

      # Map errors to HTTP responses. Encapsulates conditional logic.
      def handle_service_error(response, error)
        case error
        when Domain::TaskNotFoundError
          respond_error(response, 404, error.message)
        when Domain::ValidationError
          respond_error(response, 400, error.message)
        else
          respond_error(response, 500, 'Internal server error')
        end
      end

      # Write JSON success response. Single responsibility.
      def respond_success(response, status, data)
        response.status = status
        response['Content-Type'] = 'application/json'
        if data
          response.body = JSON.generate({ success: true, data: data })
        end
      end

      # Write error response. Separated from success — each does one thing.
      def respond_error(response, status, message)
        response.status = status
        response['Content-Type'] = 'application/json'
        response.body = JSON.generate({ success: false, error: message })
      end
    end
  end
end
