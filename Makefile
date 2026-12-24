# Run `make` or `make help` to list every command.
.DEFAULT_GOAL := help
.PHONY: help up down restart build logs ps shell bash dbshell redis-cli \
        migrate makemigrations superuser test cov lint format clean

DC  := docker compose
WEB := $(DC) exec web

## —— Docker stack ————————————————————————————————————————————————
up: ## Build images and start all services in the background
	$(DC) up -d --build
down: ## Stop and remove all containers (data volumes are kept)
	$(DC) down
restart: ## Restart all services
	$(DC) restart
build: ## Rebuild the Django image (after changing requirements)
	$(DC) build
logs: ## Follow logs of all services (make logs s=worker for one service)
	$(DC) logs -f $(s)
ps: ## Show the status of every service
	$(DC) ps

## —— Django ——————————————————————————————————————————————————————
shell: ## Open the Django shell inside the web container
	$(WEB) python manage.py shell
bash: ## Open a bash shell inside the web container
	$(WEB) bash
migrate: ## Apply database migrations
	$(WEB) python manage.py migrate
makemigrations: ## Create new migrations from model changes
	$(WEB) python manage.py makemigrations
superuser: ## Create an admin user
	$(WEB) python manage.py createsuperuser

## —— Databases ———————————————————————————————————————————————————
dbshell: ## Open psql on the Postgres container
	$(DC) exec db sh -c 'psql -U $$POSTGRES_USER -d $$POSTGRES_DB'
redis-cli: ## Open redis-cli on the Redis container
	$(DC) exec redis redis-cli

## —— Quality —————————————————————————————————————————————————————
test: ## Run the test suite inside the web container
	$(WEB) pytest
cov: ## Run tests with a coverage report
	$(WEB) pytest --cov --cov-report=term-missing
lint: ## Check lint and formatting (no changes)
	ruff check . && ruff format --check .
format: ## Auto-fix lint issues and format the code
	ruff check . --fix && ruff format .

## —— Cleanup —————————————————————————————————————————————————————
clean: ## Delete caches and coverage files
	find . -type d -name __pycache__ -not -path './.venv/*' -prune -exec rm -rf {} +
	rm -rf .pytest_cache .ruff_cache .coverage htmlcov

help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} \
	  /^## /  {sub(/^## /, ""); printf "\n\033[1m%s\033[0m\n", $$0; next} \
	  /^[a-zA-Z_-]+:.*## / {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
