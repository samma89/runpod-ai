.PHONY: help build build-no-cache push up down logs clean rebuild

# Default target
help:
	@echo "ComfyUI Docker - Available Commands:"
	@echo ""
	@echo "  make build          - Build the Docker image"
	@echo "  make build-no-cache - Build without cache"
	@echo "  make push           - Build and push to registry"
	@echo "  make up             - Start container with docker-compose"
	@echo "  make down           - Stop container"
	@echo "  make logs           - Show container logs"
	@echo "  make clean          - Remove workspace initialization flag"
	@echo "  make rebuild        - Clean and rebuild everything"
	@echo "  make exec           - Execute bash in running container"
	@echo ""

# Build the Docker image
build:
	@chmod +x build.sh
	@./build.sh

# Build without cache
build-no-cache:
	@chmod +x build.sh
	@./build.sh --no-cache

# Build and push to registry
push:
	@chmod +x build.sh
	@./build.sh --push

# Start container using docker-compose
up:
	@mkdir -p workspace
	docker-compose up -d

# Stop container
down:
	docker-compose down

# Show logs
logs:
	docker-compose logs -f

# Clean workspace initialization flag (triggers fresh install)
clean:
	@if [ -f workspace/.comfyui_initialized ]; then \
		rm -f workspace/.comfyui_initialized; \
		echo "Initialization flag removed. Container will reinstall on next start."; \
	else \
		echo "No initialization flag found."; \
	fi

# Full rebuild
rebuild: clean down build up

# Execute bash in running container
exec:
	docker-compose exec comfyui bash

# Stop all ComfyUI containers
stop-all:
	docker ps -a | grep comfyui | awk '{print $$1}' | xargs -r docker stop

# Remove all ComfyUI containers
remove-all:
	docker ps -a | grep comfyui | awk '{print $$1}' | xargs -r docker rm
