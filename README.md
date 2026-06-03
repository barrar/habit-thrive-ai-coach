# Habit Thrive AI Coach

Habit Thrive AI Coach is a local-first AI life coaching app built with Flutter. It is designed to help users turn everyday reflections into clearer next steps, reminders, check-ins, and saved personal context.

The app combines a conversational coaching interface with structured follow-through. Users can chat with the coach, review remembered context, manage reminders, update profile preferences, and choose between supported Gemini models from the app settings.

## Supported Devices

Habit Thrive AI Coach is built as a cross-platform Flutter app and supports:

- iPhone
- Android phones
- Web browsers

The repository also includes Flutter desktop project scaffolding for macOS, Windows, and Linux, but the primary publishing targets are iPhone, Android, and Web.

## Features

- AI coaching chat powered by Google Gemini
- Local-first storage using Hive CE
- Profile and preference management
- Reminder and check-in workflows
- Memory review so users can inspect saved context
- Safety screen with wellness disclaimers and crisis resources
- Settings for selecting Gemini Flash or Gemini Pro model variants

## Tech Stack

- Flutter
- Riverpod
- GoRouter
- Hive CE
- Google Generative AI SDK
- flutter_local_notifications

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

### Gemini API Key

The app expects a Gemini API key at build/run time. Provide it with `--dart-define`:

```bash
flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY
```

Do not commit real API keys or local environment files to source control.

## Notes

Habit Thrive AI Coach provides general wellness coaching. It is not therapy, not medical advice, and not for emergencies.
