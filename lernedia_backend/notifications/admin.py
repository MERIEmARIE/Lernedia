from django.contrib import admin
from .models import DeviceRegistration


@admin.register(DeviceRegistration)
class DeviceRegistrationAdmin(admin.ModelAdmin):
    list_display = (
        "id",
        "user",
        "is_active",
        "reminder_enabled",
        "reminder_time",
        "timezone",
        "updated_at",
    )

    list_filter = (
        "is_active",
        "reminder_enabled",
        "timezone",
    )

    search_fields = (
        "fcm_token",
        "user__username",
        "user__email",
    )