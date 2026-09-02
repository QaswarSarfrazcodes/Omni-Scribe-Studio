# techstack.md — OmniScribe Studio
### Full Technology Stack Reference (pinned versions + why)

---

## 1. Frontend — Flutter 3.24+ / Dart 3.5+

```yaml
name: omniscribe_studio
environment:
  sdk: '>=3.5.0 <4.0.0'
  flutter: '>=3.24.0'

dependencies:
  flutter:
    sdk: flutter

  # State management
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5

  # Routing & DI
  go_router: ^14.6.2
  get_it: ^8.0.2
  injectable: ^2.5.0

  # Networking
  dio: ^5.7.0
  connectivity_plus: ^6.1.0
  pretty_dio_logger: ^1.4.0   # dev-only network logging

  # Backend / Auth
  supabase_flutter: ^2.8.0
  flutter_secure_storage: ^9.2.2

  # Media
  video_player: ^2.9.2
  chewie: ^1.8.5
  image_picker: ^1.1.2
  file_picker: ^8.1.4
  video_compress: ^3.1.3        # client-side compression before upload

  # Content rendering
  flutter_markdown: ^0.7.4+1
  flutter_highlight: ^0.7.0     # code block syntax highlighting inside markdown

  # UI / Design system
  google_fonts: ^6.2.1
  flutter_animate: ^4.5.2
  flutter_spinkit: ^5.2.1
  shimmer: ^3.0.0
  flutter_svg: ^2.0.16

  # Utilities
  share_plus: ^10.1.2
  cached_network_image: ^3.4.1
  path_provider: ^2.1.5
  uuid: ^4.5.1
  intl: ^0.19.0
  isar: ^3.1.0+1                # local cache for project titles/offline read-only list
  isar_flutter_libs: ^3.1.0+1

  # Push
  firebase_core: ^3.8.0
  firebase_messaging: ^15.1.6

dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.7
  mocktail: ^1.0.4
  integration_test:
    sdk: flutter
  build_runner: ^2.4.13
  injectable_generator: ^2.6.2
  isar_generator: ^3.1.0+1
  flutter_lints: ^5.0.0
  golden_toolkit: ^0.15.0        # golden/widget screenshot tests
```

**Why each category:**
- **flutter_bloc over Riverpod/Provider/GetX:** the app's core loop (record → upload → multi-stage AI generation → refine) is a strict state machine, not simple prop-drilling. BLoC's Event→State contract is the easiest of the four to write exhaustive `bloc_test` unit tests against — directly serving the TDD requirement.
- **go_router:** needed for FCM deep-linking (tap notification → specific project) and for the web admin panel's URL-addressable routes (`/admin/users`, `/admin/logs`).
- **isar (not sqflite/hive):** used narrowly — only to cache the list of project titles/thumbnails for the "always-online, read-only cache" fallback in NFR-11; not a full offline sync engine, keeping scope matched to the MVP decision.
- **video_compress:** compresses video client-side before upload to stay under free-tier bandwidth/time budgets and speed up the "Uploading" stage.

---

## 2. Backend — Python 3.11 / FastAPI

```
fastapi==0.115.5
uvicorn[standard]==0.32.1
google-genai==0.3.0
pydantic==2.10.3
python-multipart==0.0.17
slowapi==0.1.9              # rate limiting per IP
firebase-admin==6.6.0        # server-side push trigger
supabase==2.10.0             # server-side Supabase client (service role)
httpx==0.28.1                 # calling Pollinations AI endpoint
python-dotenv==1.0.1
```

**Why FastAPI over Flask/Django:** async-native (important for concurrent video uploads + Gemini calls without blocking), typed request/response models via Pydantic reduce a whole class of bugs, and it matches the reference implementation in the source repo almost 1:1, minimizing rewrite risk.

---

## 3. Infrastructure (all $0/month at MVP scale)

| Layer | Provider | Free Quota | Notes |
|---|---|---|---|
| LLM | Google AI Studio (Gemini 2.0 Flash) | 1,500 req/day, 15 RPM | No card. Use AI Studio key, **not** Vertex AI (Vertex requires billing account even on "free" tier). |
| Image gen | Pollinations AI | Unlimited | Open HTTP GET/POST, no key |
| Backend host | Render.com Web Service | 750 hrs/month | Free tier spins down after 15 min idle — mitigated by health-check ping + "waking up" UI state |
| DB + Auth + Storage | Supabase | 500MB DB, 50k MAU, 1GB storage | Single project covers all three |
| Push | Firebase Cloud Messaging | Unlimited | Requires a Firebase project (free Spark plan) |
| Admin panel hosting | Render Static Site or Firebase Hosting | Free | Static Flutter Web build output |
| CI | GitHub Actions | 2,000 min/month free (public/private repo dependent) | Runs `flutter test` + `bloc_test` suite on every push |

---

## 4. Local Dev Tooling
- Flutter SDK 3.24+, Dart SDK 3.5+
- Android Studio / VS Code with Flutter + Dart plugins
- `flutterfire_cli` for Firebase config generation
- `supabase` CLI for local schema migrations (`supabase db diff`, `supabase db push`)
- Postman/Insomnia collection for backend endpoint testing before wiring the Flutter client
