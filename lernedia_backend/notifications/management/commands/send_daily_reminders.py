from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from django.core.management.base import BaseCommand
from django.utils import timezone

from notifications.models import DeviceRegistration
from notifications.services import send_push_notification


class Command(BaseCommand):
    help = "Send daily learning reminders to registered devices."

    def handle(self, *args, **options):
        now_utc = timezone.now()

        devices = DeviceRegistration.objects.filter(
            is_active=True,
            reminder_enabled=True,
            reminder_time__isnull=False,
        )

        sent = 0
        skipped = 0
        failed = 0

        for device in devices:
            try:
                local_now = now_utc.astimezone(
                    ZoneInfo(device.timezone)
                )
            except (ZoneInfoNotFoundError, ValueError):
                self.stderr.write(
                    f"Device {device.id}: invalid timezone."
                )
                failed += 1
                continue

            if local_now.date() == device.last_reminder_sent_date:
                skipped += 1
                continue

            current_time = local_now.time().replace(
                second=0,
                microsecond=0,
            )

            if current_time < device.reminder_time:
                continue

            try:
                send_push_notification(
                    fcm_token=device.fcm_token,
                    title="Time to learn!",
                    body=(
                        "Your daily learning session is waiting "
                        "for you on Lernedia."
                    ),
                )

                device.last_reminder_sent_date = local_now.date()
                device.save(update_fields=[
                    "last_reminder_sent_date"
                ])

                sent += 1

                self.stdout.write(
                    self.style.SUCCESS(
                        f"Reminder sent to device {device.id}."
                    )
                )

            except Exception as error:
                failed += 1
                self.stderr.write(
                    f"Device {device.id}: notification failed: {error}"
                )

        self.stdout.write(
            f"Finished. Sent: {sent}, skipped: {skipped}, failed: {failed}."
        )