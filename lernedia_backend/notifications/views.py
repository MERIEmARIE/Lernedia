
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, serializers
from rest_framework.permissions import IsAuthenticated

from .models import DeviceRegistration


class DeviceRegistrationSerializer(serializers.ModelSerializer):
    fcm_token = serializers.CharField()

    class Meta:
        model = DeviceRegistration
        fields = [
            "fcm_token",
            "reminder_enabled",
            "reminder_time",
            "timezone",
        ]

    def validate(self, attrs):
        enabled = attrs.get("reminder_enabled", False)
        reminder_time = attrs.get("reminder_time")

        if enabled and reminder_time is None:
            raise serializers.ValidationError({
                "reminder_time": (
                    "A reminder time is required when reminders are enabled."
                )
            })

        return attrs


class DeviceRegistrationView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = DeviceRegistrationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        data = serializer.validated_data
        token = data["fcm_token"]

        device, created = DeviceRegistration.objects.update_or_create(
            fcm_token=token,
            defaults={
                "user": request.user,
                "is_active": True,
                "reminder_enabled": data.get("reminder_enabled", False),
                "reminder_time": data.get("reminder_time"),
                "timezone": data.get("timezone", "Africa/Algiers"),
            },
        )

        return Response(
            {
                "message": "Device registered successfully.",
                "device_id": device.id,
                "user_id": request.user.id,
                "created": created,
                "reminder_enabled": device.reminder_enabled,
                "reminder_time": device.reminder_time,
                "timezone": device.timezone,
            },
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )
