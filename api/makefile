# ─── Config ───────────────────────────────────────────────────────────────────

MIGRATIONS_DIR := db/migrations/version1
SEEDS_DIR      := db/seeds
ENV_FILE       := .env

OPENAPI_SPEC   := openapi/openapi.yaml
OPENAPI_CFG    := oapi-codegen.yaml
OPENAPI_OUT    := internal/api/gen.go

-include $(ENV_FILE)
export

DATABASE_URL := $(DB_URL)

IMAGE_NAME := swanhtetaungphyo1/devlog
PLATFORMS  := linux/amd64,linux/arm64

# auto-detect container engine: podman if available, else docker
CONTAINER_ENGINE := $(shell command -v podman >/dev/null 2>&1 && echo podman || echo docker)
COMPOSE_ENGINE   := $(shell command -v podman-compose >/dev/null 2>&1 && echo podman-compose || echo docker-compose)

.PHONY: build run gen-api gen-sqlc generate \
        compose-up compose-down compose-logs \
        docker-build docker-push docker-multibuild gitlab-docker \
        migrate-create migrate-up migrate-down migrate-force migrate-version migrate-fresh migrate-drop \
        create-query seed

# ─── App ──────────────────────────────────────────────────────────────────────

build:
	@go build -o bin/app cmd/main.go

run: build
	@./bin/app -env $(ENV_FILE)

gen-api:
	@mkdir -p $(dir $(OPENAPI_OUT))
	@oapi-codegen --config $(OPENAPI_CFG) $(OPENAPI_SPEC)
	@echo "Generated $(OPENAPI_OUT) from $(OPENAPI_SPEC)"

gen-sqlc:
	@sqlc generate
	@echo "Generated DB layer from sqlc.yaml"

generate: gen-api gen-sqlc

# ─── Docker / Compose ─────────────────────────────────────────────────────────

compose-up:
	@$(COMPOSE_ENGINE) -f ../docker-compose.yaml up -d

compose-down:
	@$(COMPOSE_ENGINE) -f ../docker-compose.yaml down

compose-logs:
	@$(COMPOSE_ENGINE) -f ../docker-compose.yaml logs -f

docker-build:
	@$(CONTAINER_ENGINE) build \
		--build-arg APP_PORT=$(APP_PORT) \
		-t $(IMAGE_NAME):latest .
	@echo "Built $(IMAGE_NAME):latest using $(CONTAINER_ENGINE)"

docker-push:
	@$(CONTAINER_ENGINE) push $(IMAGE_NAME):latest

docker-multibuild:
	@$(CONTAINER_ENGINE) manifest create $(IMAGE_NAME):latest --amend 2>/dev/null || true && \
	$(CONTAINER_ENGINE) build --platform linux/amd64 -t $(IMAGE_NAME):latest-amd64 . && \
	$(CONTAINER_ENGINE) build --platform linux/arm64 -t $(IMAGE_NAME):latest-arm64 . && \
	$(CONTAINER_ENGINE) manifest create $(IMAGE_NAME):latest \
		$(IMAGE_NAME):latest-amd64 \
		$(IMAGE_NAME):latest-arm64 && \
	$(CONTAINER_ENGINE) manifest push $(IMAGE_NAME):latest docker://$(IMAGE_NAME):latest

gitlab-docker:
	$(CONTAINER_ENGINE) build \
		-t $$CI_REGISTRY_IMAGE:$$CI_COMMIT_SHORT_SHA \
		-t $$CI_REGISTRY_IMAGE:latest . && \
	$(CONTAINER_ENGINE) push $$CI_REGISTRY_IMAGE:$$CI_COMMIT_SHORT_SHA && \
	$(CONTAINER_ENGINE) push $$CI_REGISTRY_IMAGE:latest

# ─── Database ─────────────────────────────────────────────────────────────────

migrate-create:
	migrate create -ext sql -dir $(MIGRATIONS_DIR) -seq $(name)

migrate-up:
	@echo "Running migrations up..."
	@migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" up

migrate-down:
	@migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" down

migrate-force:
	@read -p "Enter version to force: " version; \
	migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" force $$version

migrate-version:
	@migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" version

migrate-fresh:
	@echo "WARNING: This will drop everything and re-run all migrations!"
	@read -p "Are you sure? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" drop -f && \
		migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" up; \
	else \
		echo "Cancelled."; \
	fi

migrate-drop:
	@echo "WARNING: This will drop all tables!"
	@read -p "Are you sure? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		migrate -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" drop -f; \
	else \
		echo "Cancelled."; \
	fi

seed:
	@echo "Running seed data..."
	@psql "$(DATABASE_URL)" -f $(SEEDS_DIR)/seeding.sql

# ─── Queries ──────────────────────────────────────────────────────────────────

create-query:
	@read -p "Enter the query_name: " name; \
	clean_name=$$(echo "$$name" | tr '[:upper:]' '[:lower:]' | tr ' ' '_'); \
	query_file="./app/db/queries/$$clean_name.sql"; \
	touch "$$query_file"; \
	echo "Created query file: $$query_file"
