
import os
from pathlib import Path

import firebase_admin
from firebase_admin import credentials
from django.core.exceptions import ImproperlyConfigured


def get_firebase_app():
    try:
        return firebase_admin.get_app()
    except ValueError:
        pass

    credentials_path = os.getenv("FIREBASE_CREDENTIALS_PATH")

    if not credentials_path:
        raise ImproperlyConfigured(
            "FIREBASE_CREDENTIALS_PATH is missing from .env"
        )

    key_file = Path(credentials_path)

    if not key_file.is_file():
        raise ImproperlyConfigured(
            f"Firebase credentials file not found: {key_file}"
        )

    credential = credentials.Certificate(str(key_file))

    return firebase_admin.initialize_app(credential)
