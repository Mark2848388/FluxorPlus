# Fluxor Plus — 0.2.3

Универсальная образовательная платформа на Flutter: AI-наставник, голосовой ввод и озвучивание ответов, направления обучения и основа для персональных учебных траекторий.

## Что реализовано
- Premium dark UI, домашний экран, направления и разделы приложения.
- Собственная иконка Fluxor Plus с Android adaptive launcher icon.
- AI Tutor с контекстом диалога через OpenAI-compatible Chat Completions.
- Голосовой ввод через `speech_to_text` (Android Speech Recognition) и озвучивание ответов через `flutter_tts` (голоса, установленные на устройстве).
- Кнопка повторного воспроизведения ответа и переключатель озвучивания.
- Supabase initialization по `--dart-define`, SQL-схема с RLS.
- GitHub Actions для анализа и release APK.

## Подключение твоего Cloudflare Worker
По умолчанию задан адрес:

`https://throbbing-grass-315c.claudebote8.workers.dev/v1/chat/completions`

Модель: `gpt-oss-120b`.

Важно: корневой адрес Worker не подтверждает, что `/v1/chat/completions` — верный маршрут. Приложение ожидает OpenAI-совместимый POST с `model` и `messages`, а ответ — `choices[0].message.content`. Если у Worker другой маршрут или JSON-контракт, измени `AI_API_URL` в GitHub Actions Variables и адаптируй `lib/features/ai/ai_service.dart`.

Не добавляй секретный токен в Dart-код или публичный APK. Если Worker защищён токеном, настрой серверную авторизацию/прокси. `AI_API_TOKEN` поддержан для локального теста, но не рекомендуется в публичной сборке.

## Голосовой режим
1. Нажми микрофон в AI Tutor и разреши доступ к микрофону.
2. Произнеси вопрос. Распознанный текст появится в поле ввода.
3. Отправь вопрос кнопкой отправки.
4. Ответ будет озвучен системным TTS, если озвучивание включено.

Распознавание речи зависит от установленного Android speech recognition engine и доступности языка. Это не постоянное прослушивание и не wake-word. Для потокового разговора с перебиваниями в реальном времени потребуется отдельный streaming STT/TTS или realtime API.

## Supabase
Создай проект и выполни `supabase/schema.sql` в SQL Editor. Добавь GitHub Actions Secrets:
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Сейчас приложение может запускаться без Supabase; полноценные экраны регистрации, облачная синхронизация истории и пользовательские курсы ещё не реализованы. Не используй `service_role` в мобильном клиенте.

## Сборка APK через GitHub
1. Создай пустой GitHub-репозиторий.
2. Загрузи содержимое этой папки в корень репозитория (так, чтобы `pubspec.yaml` лежал в корне).
3. Открой Actions → Build Fluxor Plus APK → Run workflow.
4. После завершения скачай `fluxor-plus-release-apk` в Artifacts. Иконка генерируется автоматически на этапе `Generate Fluxor Plus launcher icon`.

Workflow генерирует Android-платформу, добавляет разрешение микрофона, запускает `flutter pub get`, `flutter analyze` и `flutter build apk --release`.

## Локальная сборка
```bash
flutter create --platforms=android --org com.fluxorplus .
flutter pub get
flutter analyze
flutter build apk --release \
  --dart-define=AI_API_URL=https://throbbing-grass-315c.claudebote8.workers.dev/v1/chat/completions \
  --dart-define=AI_MODEL=gpt-oss-120b
```

## Честный статус
Это расширенная стартовая версия приложения, а не завершённый production-продукт. В этой среде Flutter SDK отсутствует, поэтому APK и `flutter analyze` здесь не запускались. Также маршрут и ответный формат Cloudflare Worker не были подтверждены живым запросом. Первую проверку компиляции и API нужно сделать через GitHub Actions.


## App icon

The Android launcher icon is `assets/fluxor_app_icon.png` and is generated during CI using `flutter_launcher_icons`.


## Исправление 0.2.3
- Переписан метод приветственного экрана AI Tutor: устранена синтаксическая ошибка Dart в `ai_tutor_page.dart`.
- Добавлен корректный `test/widget_test.dart`, который проверяет `FluxorApp` вместо отсутствующего `MyApp`.
- Обновлена версия приложения до 0.2.3+5.
