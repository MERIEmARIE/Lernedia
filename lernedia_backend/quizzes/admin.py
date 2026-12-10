
from django.contrib import admin

from .models import Quiz, QuizAttempt, QuizAnswer


class QuizAnswerInline(admin.TabularInline):
    model = QuizAnswer
    extra = 0
    readonly_fields = ("question_index", "selected_answer", "is_correct")


@admin.register(Quiz)
class QuizAdmin(admin.ModelAdmin):
    list_display = (
        "article_title",
        "category",
        "created_at",
    )
    list_filter = ("category", "created_at")
    search_fields = ("article_title",)


@admin.register(QuizAttempt)
class QuizAttemptAdmin(admin.ModelAdmin):
    list_display = (
        "user",
        "quiz",
        "score",
        "total_questions",
        "attempted_at",
    )
    list_filter = ("attempted_at",)
    search_fields = ("user__username", "quiz__article_title")
    readonly_fields = ("attempted_at",)
    inlines = [QuizAnswerInline]


@admin.register(QuizAnswer)
class QuizAnswerAdmin(admin.ModelAdmin):
    list_display = (
        "attempt",
        "question_index",
        "selected_answer",
        "is_correct",
    )
    list_filter = ("is_correct",)
