# 🧹 Clean Code Ruby

A simple REST API (Task Manager) built in Ruby that adopts **all principles** from [clean-code-javascript](https://github.com/ryanmcdermott/clean-code-javascript) by Robert C. Martin, showcasing idiomatic Ruby.

Minimal dependencies (WEBrick + Minitest). This project demonstrates how Ruby's philosophy of "developer happiness" naturally aligns with clean code.

## Quick Start

```bash
# Install dependencies
bundle install

# Run the server
make run

# Run tests
make test

# Test with curl
curl -X POST http://localhost:8080/tasks \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn Clean Code","description":"Read and practice"}'

curl http://localhost:8080/tasks
```

## Project Structure

```
clean-code-ruby/
├── lib/
│   ├── config.rb                    # Configuration (frozen)
│   ├── domain/
│   │   ├── task.rb                  # Task entity (frozen Struct)
│   │   ├── task_status.rb           # Status constants
│   │   ├── errors.rb               # Domain exceptions
│   │   └── validators.rb           # Validation module
│   ├── handler/
│   │   └── task_handler.rb          # HTTP handlers
│   ├── repository/
│   │   └── task_repository.rb       # In-memory implementation
│   ├── server/
│   │   └── server.rb               # WEBrick server + routing
│   ├── service/
│   │   └── task_service.rb          # Business logic
│   └── shared/
│       └── logger.rb               # Logger
├── test/
│   ├── test_helper.rb
│   └── service/
│       └── task_service_test.rb     # Unit tests (Minitest)
├── app.rb                           # Entry point
├── Gemfile
├── Makefile
├── Rakefile
└── README.md
```

## Clean Code Principles Applied

### 1. Variables
- **Meaningful names**: `task.title`, `task.created_at` — no abbreviations
- **Searchable constants**: `TaskStatus::PENDING`, `DEFAULT_PORT`
- **No redundant context**: Struct fields without prefix
- **Default parameters**: `description: ''` — idiomatic Ruby keyword args
- **Frozen objects**: `freeze` prevents mutation — no side effects

### 2. Functions
- **Do one thing**: Each method has single responsibility
- **Keyword arguments**: Self-documenting, replaces positional params
- **No flags**: `case/when` for routing, separate methods per verb
- **No side effects**: Frozen Struct creates new instance on "update"
- **No globals**: All state in instances, injected via constructor
- **Encapsulate conditionals**: `TaskStatus.valid?(status)`

### 3. Objects & Data Structures
- **Frozen Struct**: Immutable entities — `Task.new(...).freeze`
- **Private state**: `@tasks` hash inside repository, inaccessible outside
- **Duck typing**: No explicit interface — objects just respond to methods

### 4. Classes (Composition)
- **Composition over inheritance**: `TaskService` HAS-A repository, HAS-A logger
- **Proper inheritance only for errors**: `TaskNotFoundError < StandardError`
- **Modules for namespacing**: `CleanCode::Domain`, `CleanCode::Service`

### 5. SOLID
- **SRP**: Each class/module = one responsibility
- **OCP**: Implement same duck-type methods for new repository
- **LSP**: Any object responding to `create`, `find_by_id`, etc. works
- **ISP**: Small method sets — duck typing natural ISP
- **DIP**: Constructor injection with keyword arguments

### 6. Testing
- **Single concept per test**: One `assert` scenario per method
- **Isolated**: Fresh service per test via `create_service` helper
- **Minitest**: Ruby's built-in — no external framework needed

### 7. Concurrency
- **Mutex**: Thread-safe repository with `@mutex.synchronize`
- **Frozen objects**: Immutable Task structs safe to share
- **Signal handling**: Graceful shutdown via `trap('INT')`

### 8. Error Handling
- **Never ignored**: `rescue` blocks transform to HTTP responses
- **Custom exceptions**: `TaskNotFoundError`, `ValidationError`
- **case/when on exception type**: Clean error mapping

### 9. Formatting
- **RuboCop**: Standard Ruby style. `frozen_string_literal: true` header.
- **snake_case** methods, **PascalCase** classes, **UPPER_CASE** constants.

### 10. Comments
- **Comments explain WHY** (design decisions), not WHAT
- **No commented-out code**, no journal comments

---

## Ruby Idiomatic Features

| Feature | Clean Code Principle |
|---------|---------------------|
| `freeze` | No side effects, immutability |
| Keyword arguments | Self-documenting, minimal params |
| Duck typing | Interface segregation by nature |
| `case/when` | No flags, clean branching |
| Modules | Namespace + mixin, composition |
| Blocks (`&:to_h`) | Functional style |
| `frozen_string_literal` | Immutable strings |
| `Struct` with `keyword_init` | Concise immutable entities |

---

## Inspired By

- [clean-code-javascript](https://github.com/ryanmcdermott/clean-code-javascript) by Ryan McDermott
- [Clean Code](https://www.amazon.com/Clean-Code-Handbook-Software-Craftsmanship/dp/0132350882) by Robert C. Martin
- [Ruby Style Guide](https://rubystyle.guide/)

## License

MIT
