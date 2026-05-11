-include .env
export

LOCAL = docker compose -p devlog-local -f docker-compose.yml
TEST  = docker compose -p devlog-test -f docker-compose.test.yml
MIGRATIONS_DIR=backend/internal/db/migrations
GOOSE_MIGRATION_DIR=$(MIGRATIONS_DIR)


## Local dev environment
local-up: ## Start local dev environment
	$(LOCAL) up -d --build

local-down: ## Stop local dev environment
	$(LOCAL) down

local-logs: ## Tail logs from api
	$(LOCAL) logs -f api

local-restart-api: ## Restart only the api service
	$(LOCAL) restart api

local-infra: ## Start only postgres
	$(LOCAL) up -d postgres

# Build
build: ## Build the backend binary
	@cd backend && go build -o ../bin/api ./cmd/api

# Code generation
generate: ## Run all code generation
	@$(MAKE) generate-sqlc
	@$(MAKE) generate-openapi-go
	@$(MAKE) generate-orval

generate-orval: ## Generate frontend API hooks from OpenAPI spec
	@cd front && pnpm generate

generate-sqlc: ## Generate SQLC
	@cd backend && sqlc generate

generate-openapi-go: ## Generate Go server from OpenAPI spec
	@rm -rf backend/internal/api/gen
	@mkdir -p backend/internal/api/gen
	@docker run --rm \
		-v "$(PWD)":/local \
		openapitools/openapi-generator-cli:v7.9.0 generate \
		-i /local/openapi/openapi.yaml \
		-g go-server \
		-o /local/backend/internal/api/gen \
		--additional-properties=onlyInterfaces=true,outputAsLibrary=true,router=chi

test-up: ## Start test environment
	$(TEST) up -d

test-down: ## Stop test environment
	$(TEST) down

run-e2e-tests: ## Run all E2E tests
	$(TEST) exec -it testrunner gotestsum --format testdox ./internal/api/e2e/...

# make run-e2e-test TestProjectCreate
run-e2e-test: ## Run a single E2E test: make run-e2e-test TestProjectCreate
	$(eval TEST_NAME := $(word 2,$(MAKECMDGOALS)))
	$(TEST) exec -it testrunner go test -v -count=1 -run "$(TEST_NAME)" ./internal/api/e2e/...

migrate-create: ## Create a new migration: make migrate-create name=add_users
	goose -dir $(MIGRATIONS_DIR) create $(name) sql -s

migrate-setup: ## Create required schemas
	psql $(GOOSE_DBSTRING) -c "CREATE SCHEMA IF NOT EXISTS custom;"

migrate-up: migrate-setup ## Apply all pending migrations
	goose -dir $(MIGRATIONS_DIR) up

migrate-down: ## Roll back the last migration
	goose -dir $(MIGRATIONS_DIR) down

migrate-reset: ## Roll back all migrations
	goose -dir $(MIGRATIONS_DIR) reset

migrate-status: ## Show migration status
	goose -dir $(MIGRATIONS_DIR) status

check: check-format ## Run all checks (format, build, lint)
	@$(MAKE) -j3 check-go-build check-go-lint check-front-lint

check-format:
	$(LOCAL) exec api gofumpt -w .
	$(LOCAL) exec api go mod tidy

check-go-build:
	$(LOCAL) exec api go build -o /dev/null ./...

check-go-lint:
	$(LOCAL) exec api golangci-lint run ./...

check-front-lint:
	@cd front && pnpm run lint

gofmt: ## Format backend code
	@cd backend && gofmt -w ./internal

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

%:
	@:
