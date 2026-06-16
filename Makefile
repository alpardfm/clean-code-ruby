.PHONY: run test install clean

# Install dependencies
install:
	bundle install

# Run the server
run:
	ruby app.rb

# Run all tests
test:
	ruby -Ilib -Itest test/service/task_service_test.rb

# Clean
clean:
	rm -rf vendor/ .bundle/
