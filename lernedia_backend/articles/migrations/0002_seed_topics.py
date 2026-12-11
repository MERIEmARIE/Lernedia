from django.db import migrations


DEFAULT_TOPICS = [
    ('AI', 'Artificial intelligence and machine learning'),
    ('Science', 'Science and scientific discoveries'),
    ('Psychology', 'Human behavior and psychology'),
    ('Health', 'Health and physical well-being'),
    ('History', 'History and historical events'),
    ('Business', 'Business, economics, and entrepreneurship'),
    ('Philosophy', 'Philosophy and critical thinking'),
]


def seed_topics(apps, schema_editor):
    Topic = apps.get_model('articles', 'Topic')

    for name, description in DEFAULT_TOPICS:
        Topic.objects.get_or_create(
            name=name,
            defaults={'description': description},
        )


def remove_seed_topics(apps, schema_editor):
    Topic = apps.get_model('articles', 'Topic')
    Topic.objects.filter(name__in=[name for name, _ in DEFAULT_TOPICS]).delete()


class Migration(migrations.Migration):
    dependencies = [
        ('articles', '0001_initial'),
    ]

    operations = [
        migrations.RunPython(seed_topics, remove_seed_topics),
    ]
