from django.contrib.auth.models import User
from django.contrib.auth.password_validation import validate_password
from django.db import transaction
from rest_framework import serializers

from .models import UserProfile


class RegisterSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField(
        write_only=True,
        validators=[validate_password]
    )
    full_name = serializers.CharField(max_length=150)
    phone_number = serializers.CharField(
        max_length=20,
        required=False,
        allow_blank=True
    )
    occupation = serializers.CharField(
        max_length=100,
        required=False,
        allow_blank=True
    )
    age = serializers.IntegerField(
        required=False,
        allow_null=True,
        min_value=1,
        max_value=120
    )
    learning_goal = serializers.CharField(
        required=False,
        allow_blank=True
    )

    def validate_email(self, value):
        email = value.strip().lower()

        if User.objects.filter(username__iexact=email).exists():
            raise serializers.ValidationError(
                "An account with this email already exists."
            )

        if User.objects.filter(email__iexact=email).exists():
            raise serializers.ValidationError(
                "An account with this email already exists."
            )

        return email

    @transaction.atomic
    def create(self, validated_data):
        email = validated_data["email"]
        full_name = validated_data["full_name"].strip()

        user = User.objects.create_user(
            username=email,
            email=email,
            password=validated_data["password"],
            first_name=full_name
        )

        UserProfile.objects.create(
            user=user,
            phone_number=validated_data.get("phone_number", ""),
            occupation=validated_data.get("occupation", ""),
            age=validated_data.get("age"),
            learning_goal=validated_data.get("learning_goal", "")
        )

        return user


class UserProfileSerializer(serializers.ModelSerializer):
    id = serializers.IntegerField(
        source="user.id",
        read_only=True
    )

    email = serializers.EmailField(
        source="user.email",
        read_only=True
    )

    full_name = serializers.CharField(
        source="user.first_name",
        required=False,
        max_length=150
    )

    class Meta:
        model = UserProfile
        fields = [
            "id",
            "email",
            "full_name",
            "phone_number",
            "occupation",
            "age",
            "learning_goal",
        ]

    def validate_age(self, value):
        if value is not None and not 1 <= value <= 120:
            raise serializers.ValidationError(
                "Age must be between 1 and 120."
            )
        return value

    @transaction.atomic
    def update(self, instance, validated_data):
        user_data = validated_data.pop("user", {})

        if "first_name" in user_data:
            instance.user.first_name = user_data["first_name"].strip()
            instance.user.save(update_fields=["first_name"])

        return super().update(instance, validated_data)
