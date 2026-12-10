
from django.db import transaction
from django.shortcuts import get_object_or_404

from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response

from .models import Topic, UserTopic, SavedArticle, ReadingHistory
from .serializers import (
    SavedArticleSerializer,
    ReadingHistorySerializer,
)


@api_view(["GET"])
@permission_classes([AllowAny])
def topic_list(request):
    topics = Topic.objects.all().order_by("name")

    data = [
        {
            "id": topic.id,
            "name": topic.name,
            "description": topic.description,
        }
        for topic in topics
    ]

    return Response(data, status=status.HTTP_200_OK)


@api_view(["GET", "PUT"])
@permission_classes([IsAuthenticated])
def my_topics(request):
    if request.method == "GET":
        selected = UserTopic.objects.filter(
            user=request.user
        ).select_related("topic")

        data = [
            {
                "id": item.topic.id,
                "name": item.topic.name,
                "description": item.topic.description,
            }
            for item in selected
        ]

        return Response(data, status=status.HTTP_200_OK)

    topic_ids = request.data.get("topic_ids")

    if not isinstance(topic_ids, list):
        return Response(
            {"error": "topic_ids must be a list."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    if len(topic_ids) > 3:
        return Response(
            {"error": "You can select a maximum of 3 topics."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    if len(topic_ids) != len(set(topic_ids)):
        return Response(
            {"error": "Duplicate topics are not allowed."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    topics = Topic.objects.filter(id__in=topic_ids)

    if topics.count() != len(topic_ids):
        return Response(
            {"error": "One or more topic IDs are invalid."},
            status=status.HTTP_400_BAD_REQUEST,
        )

    with transaction.atomic():
        UserTopic.objects.filter(user=request.user).delete()

        UserTopic.objects.bulk_create([
            UserTopic(user=request.user, topic=topic)
            for topic in topics
        ])

    return Response(
        {
            "message": "Topics updated successfully.",
            "selected_topics": [
                {"id": topic.id, "name": topic.name}
                for topic in topics.order_by("name")
            ],
        },
        status=status.HTTP_200_OK,
    )


@api_view(["GET", "POST"])
@permission_classes([IsAuthenticated])
def saved_articles(request):
    if request.method == "GET":
        articles = SavedArticle.objects.filter(user=request.user)
        serializer = SavedArticleSerializer(articles, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    serializer = SavedArticleSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    existing = SavedArticle.objects.filter(
        user=request.user,
        article_url=serializer.validated_data["article_url"],
    ).first()

    if existing:
        return Response(
            SavedArticleSerializer(existing).data,
            status=status.HTTP_200_OK,
        )

    article = serializer.save(user=request.user)

    return Response(
        SavedArticleSerializer(article).data,
        status=status.HTTP_201_CREATED,
    )


@api_view(["DELETE"])
@permission_classes([IsAuthenticated])
def delete_saved_article(request, article_id):
    article = get_object_or_404(
        SavedArticle,
        id=article_id,
        user=request.user,
    )

    article.delete()

    return Response(
        {"message": "Article removed from your library."},
        status=status.HTTP_200_OK,
    )


@api_view(["GET", "POST"])
@permission_classes([IsAuthenticated])
def reading_history(request):
    if request.method == "GET":
        history = ReadingHistory.objects.filter(user=request.user)
        serializer = ReadingHistorySerializer(history, many=True)
        return Response(serializer.data, status=status.HTTP_200_OK)

    serializer = ReadingHistorySerializer(data=request.data)
    serializer.is_valid(raise_exception=True)

    history_entry = serializer.save(user=request.user)

    return Response(
        ReadingHistorySerializer(history_entry).data,
        status=status.HTTP_201_CREATED,
    )


@api_view(["PATCH", "DELETE"])
@permission_classes([IsAuthenticated])
def reading_history_detail(request, history_id):
    entry = get_object_or_404(
        ReadingHistory,
        id=history_id,
        user=request.user,
    )

    if request.method == "DELETE":
        entry.delete()
        return Response(
            {"message": "Reading history entry deleted."},
            status=status.HTTP_200_OK,
        )

    serializer = ReadingHistorySerializer(
        entry,
        data=request.data,
        partial=True,
    )
    serializer.is_valid(raise_exception=True)
    serializer.save()

    return Response(
        serializer.data,
        status=status.HTTP_200_OK,
    )
