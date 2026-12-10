
from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from django.shortcuts import get_object_or_404

from quizzes.models import Quiz, QuizAttempt, QuizAnswer
from quizzes.services.gemini_service import generate_quiz


@api_view(["POST"])
def generate_article_quiz(request):
    article_title = request.data.get("article_title")
    article_content = request.data.get("article_content")
    category = request.data.get("category", "General")
    article_url = request.data.get("article_url", "")

    if not isinstance(article_title, str) or not article_title.strip():
        return Response(
            {"error": "Article title is required."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    if not isinstance(article_content, str) or not article_content.strip():
        return Response(
            {"error": "Article content is required."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    if len(article_content) > 20000:
        return Response(
            {"error": "Article content is too long."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    try:
        questions = generate_quiz(
            article_title=article_title.strip(),
            article_content=article_content,
            category=category.strip() if isinstance(category, str) else "General",
            question_count=5,
        )

        quiz = Quiz.objects.create(
            article_title=article_title.strip(),
            article_url=article_url if isinstance(article_url, str) else "",
            category=category.strip() if isinstance(category, str) else "General",
            questions=questions,
        )

        return Response(
            {
                "quiz_id": quiz.id,
                "article_title": quiz.article_title,
                "category": quiz.category,
                "questions": questions,
            },
            status=status.HTTP_200_OK,
        )

    except ValueError as error:
        return Response(
            {"error": str(error)},
            status=status.HTTP_400_BAD_REQUEST,
        )

    except Exception:
        return Response(
            {"error": "Quiz generation is temporarily unavailable. Please try again."},
            status=status.HTTP_503_SERVICE_UNAVAILABLE,
        )


@api_view(["POST"])
def submit_quiz(request):
    quiz_id = request.data.get("quiz_id")
    answers = request.data.get("answers")

    if not quiz_id:
        return Response(
            {"error": "Quiz ID is required."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    if not isinstance(answers, list):
        return Response(
            {"error": "Answers must be a list."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    quiz = get_object_or_404(Quiz, id=quiz_id)
    questions = quiz.questions

    if len(answers) != len(questions):
        return Response(
            {"error": "Submit one answer for every question."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    score = 0
    answer_records = []

    for index, selected_answer in enumerate(answers):
        if (
            not isinstance(selected_answer, int)
            or isinstance(selected_answer, bool)
            or selected_answer < 0
            or selected_answer >= len(questions[index]["options"])
        ):
            return Response(
                {"error": f"Invalid answer at question {index}."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        is_correct = (
            selected_answer == questions[index]["correctIndex"]
        )

        if is_correct:
            score += 1

        answer_records.append({
            "question_index": index,
            "selected_answer": selected_answer,
            "is_correct": is_correct,
        })

    attempt = QuizAttempt.objects.create(
        user=request.user,
        quiz=quiz,
        score=score,
        total_questions=len(questions),
    )

    for answer in answer_records:
        QuizAnswer.objects.create(
            attempt=attempt,
            **answer,
        )

    return Response(
        {
            "attempt_id": attempt.id,
            "quiz_id": quiz.id,
            "article_title": quiz.article_title,
            "score": score,
            "total_questions": len(questions),
            "percentage": attempt.percentage,
            "answers": answer_records,
            "attempted_at": attempt.attempted_at,
        },
        status=status.HTTP_201_CREATED,
    )


@api_view(["GET"])
def quiz_history(request):
    attempts = (
        QuizAttempt.objects
        .filter(user=request.user)
        .select_related("quiz")
        .prefetch_related("answers")
        .order_by("-attempted_at")
    )

    data = []

    for attempt in attempts:
        data.append({
            "attempt_id": attempt.id,
            "quiz_id": attempt.quiz.id,
            "article_title": attempt.quiz.article_title,
            "category": attempt.quiz.category,
            "score": attempt.score,
            "total_questions": attempt.total_questions,
            "percentage": attempt.percentage,
            "attempted_at": attempt.attempted_at,
            "answers": [
                {
                    "question_index": answer.question_index,
                    "selected_answer": answer.selected_answer,
                    "is_correct": answer.is_correct,
                }
                for answer in attempt.answers.all()
            ],
        })

    return Response(data, status=status.HTTP_200_OK)
