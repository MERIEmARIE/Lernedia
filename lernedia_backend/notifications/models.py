
from django.db import models
from django.contrib.auth.models import User


class DeviceRegistration(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="registered_devices",
    )

    fcm_token = models.CharField(
        max_length=255,
        unique=True
    )

    is_active = models.BooleanField(default=True)

    reminder_enabled = models.BooleanField(default=False)

    reminder_time = models.TimeField(
        null=True,
        blank=True
    )

    timezone = models.CharField(
        max_length=50,
        default="Africa/Algiers"
    )

    last_reminder_sent_date = models.DateField(
        null=True,
        blank=True
    )

    created_at = models.DateTimeField(auto_now_add=True)

    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Device {self.id} - {'Active' if self.is_active else 'Inactive'}"
