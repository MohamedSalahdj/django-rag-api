"""Version 1 of the public API. Each app plugs its own v1 urls here."""

from django.urls import include, path

urlpatterns = [
    path("", include("apps.users.presentation.api.v1.urls")),
]
