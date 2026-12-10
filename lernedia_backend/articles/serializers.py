
from rest_framework import serializers
from .models import SavedArticle, ReadingHistory


class SavedArticleSerializer(serializers.ModelSerializer):
    class Meta:
        model = SavedArticle
        fields = [
            "id",
            "title",
            "summary",
            "image_url",
            "article_url",
            "category",
            "saved_at",
        ]
        read_only_fields = ["id", "saved_at"]


class ReadingHistorySerializer(serializers.ModelSerializer):
    class Meta:
        model = ReadingHistory
        fields = [
            "id",
            "title",
            "article_url",
            "category",
            "progress",
            "duration_seconds",
            "read_at",
        ]
        read_only_fields = ["id", "read_at"]

    def validate_progress(self, value):
        if value > 100:
            raise serializers.ValidationError(
                "Progress cannot exceed 100%."
            )
        return value
