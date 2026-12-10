
from django.db import models
from django.contrib.auth.models import User


class Quiz(models.Model):
    article_title = models.CharField(max_length=500)
    article_url = models.URLField(
        max_length=2000,
        blank=True
    )
    category = models.CharField(
        max_length=100,
        blank=True
    )

    questions = models.JSONField(default=list)

    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Quiz: {self.article_title}"


class QuizAttempt(models.Model):
    user = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="quiz_attempts"
    )

    quiz = models.ForeignKey(
        Quiz,
        on_delete=models.CASCADE,
        related_name="attempts"
    )

    score = models.PositiveIntegerField(default=0)
    total_questions = models.PositiveIntegerField(default=0)

    attempted_at = models.DateTimeField(auto_now_add=True)

    @property
    def percentage(self):
        if self.total_questions == 0:
            return 0

        return round(
            (self.score / self.total_questions) * 100
        )

    def __str__(self):
        return (
            f"{self.user.username}: "
            f"{self.score}/{self.total_questions}"
        )


class QuizAnswer(models.Model):
    attempt = models.ForeignKey(
        QuizAttempt,
        on_delete=models.CASCADE,
        related_name="answers"
    )

    question_index = models.PositiveIntegerField()
    selected_answer = models.PositiveIntegerField()
    is_correct = models.BooleanField(default=False)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["attempt", "question_index"],
                name="unique_question_answer_per_attempt"
            )
        ]

    def __str__(self):
        return (
            f"Answer {self.question_index} "
            f"for attempt {self.attempt_id}"
        )
