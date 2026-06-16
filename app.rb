# frozen_string_literal: true

# Application entry point.
# Wires all dependencies following the Dependency Inversion Principle.

require_relative 'lib/config'
require_relative 'lib/domain/task_status'
require_relative 'lib/domain/task'
require_relative 'lib/domain/errors'
require_relative 'lib/domain/validators'
require_relative 'lib/repository/task_repository'
require_relative 'lib/service/task_service'
require_relative 'lib/handler/task_handler'
require_relative 'lib/shared/logger'
require_relative 'lib/server/server'

config = CleanCode::Config.load
logger = CleanCode::Shared::AppLogger.new('CLEAN-CODE-RUBY')

# Dependency Injection: each layer receives its dependencies from outside.
task_repository = CleanCode::Repository::InMemoryTaskRepository.new
task_service = CleanCode::Service::TaskService.new(repository: task_repository, logger: logger)
task_handler = CleanCode::Handler::TaskHandler.new(task_service: task_service)

server = CleanCode::Server::AppServer.new(port: config.port, task_handler: task_handler, logger: logger)
server.start
