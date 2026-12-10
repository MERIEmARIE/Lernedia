from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),

    path('api/', include('core.urls')),
    path('api/accounts/', include('accounts.urls')),
    path('api/articles/', include('articles.urls')),
    path('api/quizzes/', include('quizzes.urls')),
    path('api/notifications/', include('notifications.urls')),
]