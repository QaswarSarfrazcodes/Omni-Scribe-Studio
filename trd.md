# TRD.md — OmniScribe Studio
### Technical Requirements Document
**Version:** 1.0

---

## 1. Architecture Overview

**Pattern:** Clean Architecture (Domain / Data / Presentation), 3 layers, both mobile and web-admin share the `domain` and `data` layers via one Flutter codebase with platform-conditional UI in `presentation`.

```
lib/
├── core/
│   ├── constants/           # colors, text styles, spacing tokens
│   ├── error/                # Failure classes, exception mapping
│   ├── network/              # Dio client, interceptors, connectivity check
│   ├── usecase/              # base UseCase<Type, Params> class
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── data/              # AuthRepositoryImpl, SupabaseAuthDataSource
│   │   ├── domain/            # entities, repository interface, usecases (Login, SignUp, SignOut)
│   │   └── presentation/      # bloc/, pages/, widgets/
│   ├── studio/                 # record/upload/url input, trimmer
│   ├── generation/              # AI processing screen, generation bloc, polling/streaming
│   ├── dashboard/                # content dashboard, tabs
│   ├── refiner_chat/
│   ├── projects_history/
│   ├── settings/
│   ├── notifications/
│   └── admin/                    # web-only feature module, route-guarded
├── injection_container.dart       # get_it service locator
└── main.dart
```

**Why Clean Architecture:** isolates Gemini/Supabase/Pollinations specifics inside `data`, so the `domain` layer (business rules) and `presentation` (BLoC + UI) never import a third-party SDK directly — critical when swapping free-tier providers later (e.g. Pollinations → another image API) without touching UI code.

---

## 2. Tech Stack (with reasoning)

### Frontend
| Layer | Choice | Reason |
|---|---|---|
| Framework | Flutter 3.24+ / Dart 3.5+ | Single codebase for Android, iOS, and Web admin panel |
| State management | `flutter_bloc` ^8.1.6 + `equatable` | AI generation has strict multi-step async states (Uploading → Analyzing → Writing → Done); BLoC's unidirectional Event→State flow prevents race conditions and is fully unit-testable with `bloc_test` — required for TDD workflow |
| Routing | `go_router` ^14.x | Deep-link support for notification taps (FR-71) and web-admin URL-based navigation |
| DI | `get_it` + `injectable` | Testable dependency graph; swap real repos for fakes in tests without touching widgets |
| Networking | `dio` ^5.7.0 | Interceptors for auth headers, retry-on-cold-start (Render free tier spin-down) |
| Local secure storage | `flutter_secure_storage` | Auth token persistence (NFR-05) |
| Video | `video_player` ^2.9.2 + `chewie` ^1.8.5 | Trim preview + synchronized playback |
| Media picking | `image_picker` ^1.1.2, `file_picker` ^8.1.4 | Camera record + file upload |
| Markdown | `flutter_markdown` ^0.7.4+1 + custom code-block builder | Blog rendering with syntax highlighting |
| Connectivity | `connectivity_plus` | No-internet screen (NFR-11) |
| Push | `firebase_messaging` | FCM notifications (FR-70) |
| Sharing | `share_plus` ^10.1.2 | One-tap share of any generated asset |
| Images | `cached_network_image` ^3.4.1 | Cover art caching, avoids re-downloading |
| Fonts/UI polish | `google_fonts`, `flutter_animate`, `flutter_spinkit`, `shimmer` | On-brand type + skeleton loading states |
| Testing | `flutter_test`, `bloc_test`, `mocktail`, `integration_test` | TDD — see `testcases.md` |

### Backend
| Layer | Choice | Reason |
|---|---|---|
| Framework | FastAPI (Python 3.11) | Async, typed, matches the reference `app.py` from the source repo |
| LLM | Gemini 2.0 Flash via `google-genai` SDK, **AI Studio key (not Vertex)** | Free tier: 1,500 req/day, 15 RPM, no card required |
| Image gen | Pollinations AI (Flux.1/SDXL) HTTP endpoint | Unlimited free generations, no API key, replaces paid Imagen 3 |
| Hosting | Render.com Web Service (Docker) — free instance type | 750 free hrs/month, auto HTTPS, GitHub auto-deploy |
| DB/Auth/Storage | Supabase free tier | Postgres 500MB, 50k MAU auth, 1GB file storage, built-in RLS |
| Push | Firebase Admin SDK (server-side) | Triggers FCM push after async generation finishes |

### Admin Panel
Same Flutter codebase compiled with `flutter build web`, deployed as a static site (Render Static Site or Firebase Hosting free tier), route-guarded behind `is_admin` check against Supabase session.

---

## 3. API Contract (Backend)

Base URL: `https://omniscribe-backend.onrender.com`

| Method | Path | Purpose |
|---|---|---|
| POST | `/api/v1/generate-from-upload` | multipart video file → structured JSON (blog, linkedin, twitter, timestamps, image_prompt, cover_image_url) |
| POST | `/api/v1/generate-from-url` | `{ "video_url": str }` → same JSON shape |
| POST | `/api/v1/refine` | `{ project_id, draft_field, user_message, history[] }` → `{ updated_text, critic_notes }` |
| GET | `/api/v1/health` | Uptime check, used by app to detect Render cold-start and show "waking up" state |
| POST | `/api/v1/notify` | Internal — called after async generation to trigger FCM push via Firebase Admin |

**Response envelope (generation endpoints):**
```json
{
  "title": "string",
  "blog_markdown": "string",
  "linkedin_post": "string",
  "twitter_thread": ["string", "..."],
  "timestamps": [{"time": "00:00", "title": "string"}],
  "image_prompt": "string",
  "cover_image_url": "string"
}
```

---

## 4. Security Requirements

- Supabase Row Level Security on every table: `auth.uid() = user_id` policy for `projects`, `generated_assets`, `refiner_messages`.
- Admin routes protected both client-side (route guard checking `profiles.is_admin`) and server-side (Supabase RLS policy allowing admin-only `SELECT` on aggregate views) — never trust client-side gating alone.
- Backend validates: file size ≤ 200MB, MIME type in `{video/mp4, video/quicktime, video/webm}`, and strips any executable content before forwarding to Gemini.
- No API keys (Gemini, Supabase service key) ever shipped in the Flutter client — all calls to Gemini/Pollinations happen server-side only; the Flutter app only talks to the FastAPI backend and to Supabase using the public anon key + RLS.
- Rate limiting: FastAPI-side per-IP throttle (e.g. `slowapi`) to prevent one abusive client from burning the shared 1,500 req/day Gemini quota.

---

## 5. Store Requirements

| Item | Value |
|---|---|
| App name | OmniScribe Studio |
| Android package name | `com.qaswarsarfraz.omniscribestudio` |
| iOS bundle ID | `com.qaswarsarfraz.omniscribestudio` |
| Signing | Android: upload keystore (jks) generated locally, stored outside repo; iOS: Apple Developer distribution certificate + provisioning profile (needed only when iOS submission begins) |
| Privacy policy | Static page (hosted free on GitHub Pages) — required because the app collects email + processes user-uploaded video |
| Store listing assets | Feature graphic (1024x500), 5 phone screenshots per platform, app icon (512x512), short + full description |

---

## 6. Third-Party Integrations & Credentials Needed

| Service | Credential | Where used |
|---|---|---|
| Google AI Studio | `GEMINI_API_KEY` | Backend `.env`, never in app |
| Supabase | Project URL + anon key (client), service_role key (backend only) | App `.env` (anon key only) + backend `.env` |
| Firebase | `google-services.json` (Android), `GoogleService-Info.plist` (iOS), service account JSON (backend) | App build config + backend `.env` |
| Pollinations AI | None required (open endpoint) | Backend only |
| Render.com | Deploy hook / GitHub connection | CI/CD |
