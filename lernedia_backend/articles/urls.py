
from django.urls import path
from . import views

urlpatterns = [
    path("topics/", views.topic_list, name="topic_list"),
    path("my-topics/", views.my_topics, name="my_topics"),

    path("saved/", views.saved_articles, name="saved_articles"),
    path(
        "saved/<int:article_id>/",
        views.delete_saved_article,
        name="delete_saved_article",
    ),

    path("history/", views.reading_history, name="reading_history"),
    path(
        "history/<int:history_id>/",
        views.reading_history_detail,
        name="reading_history_detail",
    ),
]
