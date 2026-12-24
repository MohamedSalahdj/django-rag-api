# RAG Platform

Retrieval-Augmented Generation API built with **Django 5.2 LTS** and **Django REST Framework**,
following Clean Architecture.

## Stack
- Django 5.2 · DRF · SimpleJWT · drf-spectacular (OpenAPI)
- PostgreSQL 16 + pgvector · Redis 7 · Celery (worker + beat)
- Docker Compose for local development
- pytest · ruff · pre-commit · GitHub Actions

## Getting started (Docker — recommended)

```bash
cp .env.example .env      # set DJANGO_SECRET_KEY and POSTGRES_PASSWORD (and DATABASE_URL to match)
make up                   # docker compose up -d --build
make superuser
```

| Service | What | Host port |
|---|---|---|
| `web` | Django dev server (runs migrations on start) | 8000 |
| `worker` | Celery worker (auto-restarts on code change) | — |
| `beat` | Celery beat scheduler | — |
| `db` | PostgreSQL 16 + pgvector | 5433 (`POSTGRES_HOST_PORT`) |
| `redis` | Celery broker, results, Django cache | 6379 (`REDIS_HOST_PORT`) |


## Running Django on the host (optional)

Keep `db` and `redis` in Docker and run Django/Celery from a virtualenv — `.env` already points at
`localhost:5433` and `localhost:6379`.

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements/dev.txt
docker compose up -d db redis
python manage.py migrate
python manage.py runserver
DJANGO_SETTINGS_MODULE=config.settings.dev celery -A config worker -l INFO
pre-commit install
```

Tests need no services: `pytest` uses in-memory SQLite and runs Celery tasks eagerly.

## Project layout

```
.
├── apps/                       # All Django apps live here
│   ├── core/                   # Shared kernel used by every app (see below)
│   └── users/                  # Auth & user accounts
├── config/                     # Project wiring only (no business code)
│   ├── settings/
│   │   ├── base.py             # Shared settings, all values read from env
│   │   ├── dev.py              # Local development (DEBUG, browsable API)
│   │   ├── prod.py             # Production hardening (HTTPS, HSTS, secure cookies)
│   │   └── test.py             # In-memory SQLite, eager Celery, fast hashing
│   ├── urls.py                 # Root URLs: admin, health, docs, /api/v1/
│   ├── api_v1.py               # Mounts each app's v1 URLs
│   ├── celery.py               # Celery application
│   ├── wsgi.py / asgi.py
├── requirements/               # base.txt · dev.txt · prod.txt
├── docker-compose.yml          # web · worker · beat · db · redis
├── Dockerfile                  # One image for dev (REQUIREMENTS=dev) and prod (gunicorn)
├── Makefile                    # Shortcuts — run `make help`
├── .env.example                # Template for .env (the real .env is never committed)
└── manage.py
```