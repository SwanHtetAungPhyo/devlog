# ─── Config ───────────────────────────────────────────────────────────────────

MIGRATIONS_DIR := db/migrations/version1
SEEDS_DIR      := db/seeds
ENV_FILE       := .env

-include $(ENV_FILE)
export

DATABASE_URL := postgres://$(DATABASE_USERNAME):$(DATABASE_PASSWORD)@$(DATABASE_HOST):$(DATABASE_PORT)/$(DATABASE_NAME)?sslmode=$(DATABASE_SSL_MODE)

IMAGE_NAME := swanhtetaungphyo1/amyanrout
PLATFORMS  := linux/amd64,linux/arm64

.PHONY: build gen-api \
        docker-local-db docker-local docker-build docker-multibuild gitlab-docker \
        migrate-create migrate-up migrate-down migrate-force migrate-version migrate-fresh migrate-drop \
        create-query seed

# ─── App ──────────────────────────────────────────────────────────────────────

build:
	@cd app && go build -o bin/app cmd/main.go

gen-api:
	@cd app && oapi-codegen --config cfg.yaml internal/docs/openapi.yaml
	@echo "Generated api/gen.go from openapi.yaml"

# ─── Docker ───────────────────────────────────────────────────────────────────

docker-local-db:
	@docker-compose -f docker/docker-compose-database.yaml up -d

docker-local:
	@docker-compose -f docker/docker-compose-local.yaml up -d

docker-build:
	cd app && \
	podman build -t $(IMAGE_NAME):latest . && \
	podman push $(IMAGE_NAME):latest

docker-multibuild:
	cd app && \
	podman manifest create $(IMAGE_NAME):latest --amend 2>/dev/null || true && \
	podman build --platform linux/amd64 -t $(IMAGE_NAME):latest-amd64 . && \
	podman build --platform linux/arm64 -t $(IMAGE_NAME):latest-arm64 . && \
	podman manifest create $(IMAGE_NAME):latest \
		$(IMAGE_NAME):latest-amd64 \
		$(IMAGE_NAME):latest-arm64 && \
	podman manifest push $(IMAGE_NAME):latest docker://$(IMAGE_NAME):latest

gitlab-docker:
	cd app && \
	docker build -t $$CI_REGISTRY_IMAGE:$$CI_COMMIT_SHORT_SHA -t $$CI_REGISTRY_IMAGE:latest . && \
	docker push $$CI_REGISTRY_IMAGE:$$CI_COMMIT_SHORT_SHA && \
	docker push $$CI_REGISTRY_IMAGE:latest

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
