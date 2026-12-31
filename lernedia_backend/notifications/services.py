from firebase_admin import messaging

from .firebase import get_firebase_app


def send_push_notification(
    fcm_token: str,
    title: str,
    body: str,
):
    get_firebase_app()

    notification = messaging.Notification(
        title=title,
        body=body,
    )

    if ":" in fcm_token:
        message = messaging.Message(
            notification=notification,
            token=fcm_token,
        )
    else:
        message = messaging.Message(
            notification=notification,
            fid=fcm_token,
        )

    response = messaging.send(message)

    return response