"""Celery application. Workers start with: celery -A config worker -l INFO"""

import os

from celery import Celery

# Same default as wsgi/asgi (safe-by-default); dev/compose set DJANGO_SETTINGS_MODULE explicitly.
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings.prod")

app = Celery("rag")
app.config_from_object("django.conf:settings", namespace="CELERY")
app.autodiscover_tasks()
