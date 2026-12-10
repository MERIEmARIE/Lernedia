
from firebase_admin import messaging

from .firebase import get_firebase_app


def send_push_notification(
    fcm_token: str,
    title: str,
    body: str,
):
    get_firebase_app()

    message = messaging.Message(
        notification=messaging.Notification(
            title=title,
            body=body,
        ),
        token=fcm_token,
    )

    response = messaging.send(message)

    return response
