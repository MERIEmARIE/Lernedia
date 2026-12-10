
import json
import os
import time

from google import genai
from google.genai import types


MODEL_NAMES = [
    "gemini-3.5-flash-lite",
    "gemini-3.5-flash",
]


def generate_quiz(article_title, article_content, category="General", question_count=5):
    api_key = os.getenv("GEMINI_API_KEY")

    if not api_key:
        raise ValueError("Gemini API key is not configured.")

    if not article_content or len(article_content.strip()) < 200:
        raise ValueError("Article content is too short to generate a quiz.")

    client = genai.Client(api_key=api_key)

    prompt = f"""
You are an educational quiz generator for Lernedia.

Generate exactly {question_count} multiple-choice questions
based ONLY on the article provided below.

Article title: {article_title}
Category: {category}

Article content:
{article_content}

Requirements:
- Each question must have exactly 4 answer options.
- Only one answer must be correct.
- Questions should test understanding, not just memorization.
- Provide a clear explanation for the correct answer.
- Do not introduce facts absent from the article.
- Use clear, accessible English.
- Return ONLY valid JSON with this structure:

{{
  "questions": [
    {{
      "prompt": "Question text",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0,
      "explanation": "Explanation",
      "revisitTitle": "Related article section",
      "revisitSummary": "Short reminder"
    }}
  ]
}}
"""

    last_error = None

    for model_name in MODEL_NAMES:
        try:
            response = client.models.generate_content(
                model=model_name,
                contents=prompt,
                config=types.GenerateContentConfig(
                    response_mime_type="application/json",
                    temperature=0.4,
                ),
            )

            if not response.text:
                raise ValueError("Gemini returned an empty response.")

            data = json.loads(response.text)
            questions = data.get("questions", [])

            if len(questions) != question_count:
                raise ValueError("Unexpected number of questions.")

            for question in questions:
                if (
                    not isinstance(question.get("prompt"), str)
                    or not isinstance(question.get("options"), list)
                    or len(question["options"]) != 4
                    or not all(isinstance(option, str) for option in question["options"])
                    or not isinstance(question.get("correctIndex"), int)
                    or isinstance(question.get("correctIndex"), bool)
                    or not 0 <= question["correctIndex"] < 4
                    or not isinstance(question.get("explanation"), str)
                    or not isinstance(question.get("revisitTitle"), str)
                    or not isinstance(question.get("revisitSummary"), str)
                ):
                    raise ValueError("Invalid question format returned by Gemini.")

            return questions

        except Exception as error:
            last_error = error
            print(f"Gemini model {model_name} failed: {type(error).__name__}")

    raise RuntimeError("All Gemini models failed to generate the quiz.") from last_error
