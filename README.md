# OmniScribe Studio

A Flutter app that turns a short video into written content: a blog post, a LinkedIn post, a thread of short posts and timestamped chapter notes, using Google Gemini multimodal models on a Python backend.

**Status:** in development.

## What's in this repository

| Folder | What it is |
| --- | --- |
| `lib/` | Flutter app (feature-first structure: onboarding, auth, generation, player, refiner chat, history, settings) |
| `video-to-blog/` | Python/Flask backend with a multi-agent blog refiner, adapted from Google's sample (see Credits) |
| `gemini-multimodal/` | Reference notebooks on multimodal prompting with Gemini (see Credits) |
| `docs/planning/` | Product, requirements, design and planning notes |

## Run the app

```bash
flutter pub get
flutter run
```

Backend setup and API keys are described in `docs/planning/ai_and_backend_setup.md`.

## Credits

- `video-to-blog/` is based on the **Video to Blog Post Generator** sample from [GoogleCloudPlatform/devrel-demos](https://github.com/GoogleCloudPlatform/devrel-demos), Copyright 2025 Google LLC, licensed under the Apache License 2.0. The original licence headers are kept in each file.
- The notebooks in `gemini-multimodal/` are Google Cloud sample notebooks by Eric Dong ([@gericdong](https://github.com/gericdong)), included for reference under their original licence.

My own work in this repository is the Flutter app in `lib/` and the changes made to integrate the backend with it.
