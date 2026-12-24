.PHONY: up down build logs ps shell dbshell migrate makemigrations superuser test lint format

up:            ## Start the whole stack in the background
	docker compose up -d --build
down:          ## Stop the stack
	docker compose down
build:
	docker compose build
logs:          ## Follow logs of all services
	docker compose logs -f
ps:
	docker compose ps
shell:         ## Django shell inside the web container
	docker compose exec web python manage.py shell
dbshell:
	docker compose exec db sh -c 'psql -U $$POSTGRES_USER -d $$POSTGRES_DB'
migrate:
	docker compose exec web python manage.py migrate
makemigrations:
	docker compose exec web python manage.py makemigrations
superuser:
	docker compose exec web python manage.py createsuperuser
test:
	docker compose exec web pytest
lint:
	ruff check . && ruff format --check .
format:
	ruff check . --fix && ruff format .
