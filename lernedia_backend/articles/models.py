
from django.db import models
from django.contrib.auth.models import User


class Topic(models.Model):
    name = models.CharField(
        max_length=100,
        unique=True
    )

    description = models.TextField(blank=True)

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.name


class UserTopic(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="selected_topics"
    )

    topic = models.ForeignKey(
        Topic,
        on_delete=models.CASCADE,
        related_name="subscribers"
    )

    selected_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["user", "topic"],
                name="unique_user_topic"
            )
        ]

    def __str__(self):
        return f"{self.user.username} - {self.topic.name}"


class SavedArticle(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="saved_articles"
    )

    title = models.CharField(max_length=500)
    summary = models.TextField(blank=True)
    image_url = models.URLField(max_length=1000, blank=True)
    article_url = models.URLField(max_length=2000)
    category = models.CharField(max_length=100, blank=True)

    saved_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["user", "article_url"],
                name="unique_saved_article_per_user"
            )
        ]
        ordering = ["-saved_at"]

    def __str__(self):
        return f"{self.title} - {self.user.username}"


class ReadingHistory(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="reading_history"
    )

    title = models.CharField(max_length=500)
    article_url = models.URLField(max_length=2000)
    category = models.CharField(max_length=100, blank=True)

    progress = models.PositiveSmallIntegerField(default=0)
    duration_seconds = models.PositiveIntegerField(default=0)

    read_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-read_at"]

    def __str__(self):
        return f"{self.user.username} read {self.title}"
