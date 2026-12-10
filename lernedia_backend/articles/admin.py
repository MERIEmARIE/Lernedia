
from django.contrib import admin

from .models import Topic, UserTopic, SavedArticle, ReadingHistory


@admin.register(Topic)
class TopicAdmin(admin.ModelAdmin):
    list_display = ("name", "created_at")
    search_fields = ("name",)


@admin.register(UserTopic)
class UserTopicAdmin(admin.ModelAdmin):
    list_display = ("user", "topic", "selected_at")
    list_filter = ("topic",)
    search_fields = ("user__username", "topic__name")


@admin.register(SavedArticle)
class SavedArticleAdmin(admin.ModelAdmin):
    list_display = ("title", "user", "category", "saved_at")
    list_filter = ("category", "saved_at")
    search_fields = ("title", "user__username", "article_url")


@admin.register(ReadingHistory)
class ReadingHistoryAdmin(admin.ModelAdmin):
    list_display = (
        "title",
        "user",
        "category",
        "progress",
        "duration_seconds",
        "read_at",
    )
    list_filter = ("category", "read_at")
    search_fields = ("title", "user__username", "article_url")
