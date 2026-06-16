# frozen_string_literal: true

require_relative '../test_helper'

# Unit tests for TaskService.
#
# Single concept per test — each test tests ONE scenario only.
# Tests are isolated — each gets a fresh service instance, no shared mutable state.
class TaskServiceTest < Minitest::Test
  # --- CreateTask tests ---

  # Single concept: happy path of creation.
  def test_create_task_with_valid_input
    service = create_service

    task = service.create_task(title: 'Write tests', description: 'Cover all')

    assert_equal 'Write tests', task.title
    assert_equal 'Cover all', task.description
    assert_equal CleanCode::Domain::TaskStatus::PENDING, task.status
    refute_nil task.id
    refute_nil task.created_at
  end

  # Single concept: validation error for empty title.
  def test_create_task_raises_for_empty_title
    service = create_service

    assert_raises(CleanCode::Domain::ValidationError) do
      service.create_task(title: '')
    end
  end

  # Single concept: whitespace-only title.
  def test_create_task_raises_for_blank_title
    service = create_service

    assert_raises(CleanCode::Domain::ValidationError) do
      service.create_task(title: '   ')
    end
  end

  # --- GetTaskById tests ---

  def test_get_task_by_id_returns_task_when_exists
    service = create_service
    created = service.create_task(title: 'Find me')

    found = service.get_task_by_id(created.id)

    assert_equal created.id, found.id
    assert_equal 'Find me', found.title
  end

  def test_get_task_by_id_raises_when_not_found
    service = create_service

    assert_raises(CleanCode::Domain::TaskNotFoundError) do
      service.get_task_by_id('nonexistent')
    end
  end

  # --- GetAllTasks tests ---

  def test_get_all_tasks_returns_empty_when_no_tasks
    service = create_service

    tasks = service.get_all_tasks

    assert_empty tasks
  end

  def test_get_all_tasks_returns_all_created
    service = create_service
    service.create_task(title: 'Task 1')
    service.create_task(title: 'Task 2')

    tasks = service.get_all_tasks

    assert_equal 2, tasks.size
  end

  # --- UpdateTask tests ---

  def test_update_task_with_valid_input
    service = create_service
    created = service.create_task(title: 'Original')

    updated = service.update_task(
      created.id,
      title: 'Updated',
      description: 'New desc',
      status: CleanCode::Domain::TaskStatus::IN_PROGRESS
    )

    assert_equal 'Updated', updated.title
    assert_equal 'New desc', updated.description
    assert_equal CleanCode::Domain::TaskStatus::IN_PROGRESS, updated.status
    assert_equal created.id, updated.id
  end

  def test_update_task_raises_for_invalid_status
    service = create_service
    created = service.create_task(title: 'Task')

    assert_raises(CleanCode::Domain::ValidationError) do
      service.update_task(created.id, title: 'Up', description: 'D', status: 'invalid')
    end
  end

  def test_update_task_raises_when_not_found
    service = create_service

    assert_raises(CleanCode::Domain::TaskNotFoundError) do
      service.update_task('nonexistent', title: 'T', description: 'D', status: 'pending')
    end
  end

  # --- DeleteTask tests ---

  def test_delete_task_removes_existing
    service = create_service
    created = service.create_task(title: 'Delete me')

    service.delete_task(created.id)

    assert_raises(CleanCode::Domain::TaskNotFoundError) do
      service.get_task_by_id(created.id)
    end
  end

  def test_delete_task_raises_when_not_found
    service = create_service

    assert_raises(CleanCode::Domain::TaskNotFoundError) do
      service.delete_task('nonexistent')
    end
  end

  private

  # Create a fresh service for each test. No shared state — avoids side effects.
  def create_service
    repository = CleanCode::Repository::InMemoryTaskRepository.new
    logger = SilentLogger.new
    CleanCode::Service::TaskService.new(repository: repository, logger: logger)
  end

  # Silent logger for tests.
  class SilentLogger
    def info(_msg); end
    def error(_msg); end
    def warn(_msg); end
  end
end
