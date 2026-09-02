# testcases.md — OmniScribe Studio
### TDD Test Case Suite (write these BEFORE implementation code, per feature)

Conventions: `TC-<FEATURE>-<NUM>`. Every test case lists **Given / When / Then**, the layer it belongs to (Unit / Bloc / Widget / Integration / Backend), and the tool used. Red→Green→Refactor for every single row.

---

## 1. Auth Feature

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-AUTH-01 | Unit | `flutter_test` + `mocktail` | A valid email + password (≥8 chars, 1 letter, 1 number) | `SignUpUseCase.call()` is invoked | Returns `Right(UserEntity)`, repository `signUp` called once with exact params |
| TC-AUTH-02 | Unit | `flutter_test` | Password is 6 chars, no number | `ValidatePasswordUseCase.call()` | Returns `Left(WeakPasswordFailure)` |
| TC-AUTH-03 | Unit | `mocktail` | Repository throws `AuthException("email already registered")` | `SignUpUseCase.call()` | Returns `Left(EmailAlreadyInUseFailure)` |
| TC-AUTH-04 | Unit | `flutter_test` | Valid email + correct password | `LoginUseCase.call()` | Returns `Right(UserEntity)` |
| TC-AUTH-05 | Unit | `mocktail` | Wrong password | `LoginUseCase.call()` | Returns `Left(InvalidCredentialsFailure)` |
| TC-AUTH-06 | Bloc | `bloc_test` | `AuthBloc` initial state `AuthInitial` | `AuthSignUpRequested` event fired with valid creds | Emits `[AuthLoading, AuthAuthenticated]` |
| TC-AUTH-07 | Bloc | `bloc_test` | `AuthBloc` initial state `AuthInitial` | `AuthSignUpRequested` with weak password | Emits `[AuthLoading, AuthFailure(WeakPasswordFailure)]` |
| TC-AUTH-08 | Bloc | `bloc_test` | Authenticated state | `AuthSignOutRequested` event | Emits `[AuthLoading, AuthUnauthenticated]`, secure storage cleared |
| TC-AUTH-09 | Bloc | `bloc_test` | `AuthBloc` initial state | `AuthGoogleSignInRequested` fired, Supabase OAuth mocked to succeed | Emits `[AuthLoading, AuthAuthenticated]` |
| TC-AUTH-10 | Widget | `flutter_test` | Auth Screen rendered, Sign Up mode | Submit tapped with empty email field | Inline error text "Email is required" shown under field, no navigation occurs |
| TC-AUTH-11 | Widget | `flutter_test` + golden | Auth Screen rendered in Dark theme | — | Matches golden file `auth_screen_dark.png` |
| TC-AUTH-12 | Integration | `integration_test` | Fresh app install (no session) | User completes full sign-up flow with valid data | App lands on Studio Home Screen, `profiles` row exists in Supabase test project |
| TC-AUTH-13 | Backend | `pytest` | N/A (auth is Supabase-managed, not backend-owned) | — | *(No backend test — auth handled entirely by Supabase SDK; covered by Bloc/Integration tests above)* |

---

## 2. Studio Input (Record / Upload / URL)

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-INPUT-01 | Unit | `flutter_test` | A video file of 45 seconds, 50MB | `ValidateVideoUseCase.call()` | Returns `Right(true)` |
| TC-INPUT-02 | Unit | `flutter_test` | A video file of 90 seconds | `ValidateVideoUseCase.call()` | Returns `Left(VideoTooLongFailure)` |
| TC-INPUT-03 | Unit | `flutter_test` | A video file of 250MB | `ValidateVideoUseCase.call()` | Returns `Left(VideoTooLargeFailure)` |
| TC-INPUT-04 | Unit | `flutter_test` | A pasted string `"not a url"` | `ValidateVideoUrlUseCase.call()` | Returns `Left(InvalidUrlFailure)` |
| TC-INPUT-05 | Unit | `flutter_test` | A pasted string `"https://youtube.com/watch?v=abc123"` | `ValidateVideoUrlUseCase.call()` | Returns `Right(true)` |
| TC-INPUT-06 | Widget | `flutter_test` | Studio Home Screen rendered | "Record Video" card tapped | Camera picker intent triggered (mocked `image_picker` channel) |
| TC-INPUT-07 | Widget | `flutter_test` | Studio Home Screen, empty Recent Projects | — | Empty-state sub-text "No projects yet — forge your first one above" visible, no illustration widget built (per spec) |
| TC-INPUT-08 | Widget | `flutter_test` | Studio Home Screen, Recent Projects loading | — | 3 shimmer placeholder cards rendered, no real card widgets |

---

## 3. Generation (Bloc + Backend)

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-GEN-01 | Bloc | `bloc_test` | `GenerationBloc` idle | `GenerationStarted(video)` fired, repository mocked to succeed | Emits `[GenUploading, GenAnalyzing, GenWriting, GenDesigningCover, GenSuccess(assets)]` in exact order |
| TC-GEN-02 | Bloc | `bloc_test` | `GenerationBloc` idle | `GenerationStarted(video)` fired, repository throws timeout after 45s | Emits `[GenUploading, ..., GenFailure(TimeoutFailure)]` |
| TC-GEN-03 | Bloc | `bloc_test` | `GenerationBloc` in `GenFailure` state | `GenerationRetried` event | Re-emits the full success/failure sequence from `GenUploading` |
| TC-GEN-04 | Unit | `mocktail` | Backend returns JSON missing `twitter_thread` key | `ParseGenerationResponseUseCase.call()` | Returns `Left(MalformedResponseFailure)` — never partially renders (per SRS business rule) |
| TC-GEN-05 | Widget | `flutter_test` | AI Processing Screen in `GenWriting` state | — | "Writing" stage icon shows active spinner, "Uploading"/"Analyzing" show checkmarks, "Designing Cover"/"Done" show pending/greyed |
| TC-GEN-06 | Widget | `flutter_test` | AI Processing Screen in `GenFailure` state | — | Orb renders in `error` tint, "Retry" button visible and tappable |
| TC-BACKEND-GEN-01 | Backend | `pytest` + `httpx` test client | A valid <60s mp4 file | POST `/api/v1/generate-from-upload` | 200 response, JSON contains all 6 required keys (`title`, `blog_markdown`, `linkedin_post`, `twitter_thread`, `timestamps`, `cover_image_url`) |
| TC-BACKEND-GEN-02 | Backend | `pytest` | A 250MB file | POST `/api/v1/generate-from-upload` | 413 response, body `{"detail": "File too large (max 200MB)"}` |
| TC-BACKEND-GEN-03 | Backend | `pytest` | A `.exe` file renamed to `.mp4` (wrong MIME) | POST `/api/v1/generate-from-upload` | 415 response |
| TC-BACKEND-GEN-04 | Backend | `pytest` | Gemini client mocked to raise an exception | POST `/api/v1/generate-from-upload` | 500 response, no unhandled exception/stack trace leaked in body |
| TC-BACKEND-GEN-05 | Backend | `pytest` | 11 requests from the same IP within 60s | POST `/api/v1/generate-from-upload` (11th call) | 429 Too Many Requests (per `slowapi` "10/minute" limit) |
| TC-BACKEND-GEN-06 | Backend | `pytest` | Invalid/unreachable `video_url` | POST `/api/v1/generate-from-url` | 500 response with a descriptive (non-leaking) error message |

---

## 4. Content Dashboard

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-DASH-01 | Widget | `flutter_test` | Dashboard loaded with full asset data | — | All 4 tabs render without exception; Blog tab is selected by default |
| TC-DASH-02 | Widget | `flutter_test` | LinkedIn tab active, post text = 2850 chars | — | Character counter renders in `warning` color |
| TC-DASH-03 | Widget | `flutter_test` | LinkedIn tab active, post text = 3050 chars | — | Character counter renders in `error` color |
| TC-DASH-04 | Unit | `flutter_test` | `twitter_thread` list of 4 strings | `JoinThreadForCopyUseCase.call()` | Returns a single string with tweets separated by `"\n\n---\n\n"` |
| TC-DASH-05 | Widget | `flutter_test` | Blog tab active, "Copy" tapped | — | `Clipboard.setData` called once with the full markdown string; success snackbar shown |
| TC-DASH-06 | Widget | `flutter_test` | Chapters tab active, a timestamp row tapped | — | Navigation event fired to Synchronized Video Player with correct `seekTo` argument |
| TC-DASH-07 | Widget | `flutter_test` | `generated_assets.blog_markdown` is null (malformed save) | — | Blog tab shows "This section couldn't be generated — try Refine with AI" message, not a crash |
| TC-DASH-08 | Widget | `flutter_test` + golden | Dashboard rendered, Dark theme, full data | — | Matches golden file `content_dashboard_dark.png` |

---

## 5. Refiner Chat

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-REFINE-01 | Bloc | `bloc_test` | `RefinerBloc` idle, target = "blog_markdown" | `RefineRequested("make it shorter")` fired, backend mocked to succeed | Emits `[RefineLoading, RefineResponseReceived(updatedText, criticNotes)]` |
| TC-REFINE-02 | Bloc | `bloc_test` | `RefinerBloc` in `RefineResponseReceived` | `RefineAccepted` event | Emits `[RefineAccepting, RefineAccepted]`; `generated_assets.version` incremented by 1 via mocked repo call |
| TC-REFINE-03 | Bloc | `bloc_test` | `RefinerBloc` in `RefineResponseReceived` | `RefineDiscarded` event | Emits `[RefineIdle]`; no repository write call made |
| TC-REFINE-04 | Unit | `flutter_test` | 6 existing chat messages for a project | `TrimRefinerHistoryUseCase.call()` | Returns only the most recent 5 messages (per SRS FR-53 cap) |
| TC-REFINE-05 | Widget | `flutter_test` | Refiner modal opened, empty history | — | Friendly empty-state prompt text visible ("Tell me what to change...") |
| TC-REFINE-06 | Widget | `flutter_test` | Message sent, awaiting backend | — | Animated typing-dots bubble rendered in place of a response |
| TC-BACKEND-REFINE-01 | Backend | `pytest` | Valid `project_id`, `current_text`, `user_message` | POST `/api/v1/refine` | 200 response with both `updated_text` and `critic_notes` non-empty strings |

---

## 6. Projects History

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-HIST-01 | Unit | `flutter_test` | A list of 10 projects, search query "flutter" | `FilterProjectsUseCase.call()` | Returns only projects whose title contains "flutter" (case-insensitive) |
| TC-HIST-02 | Unit | `flutter_test` | A list of projects, date-range filter Jan 1–15 | `FilterProjectsUseCase.call()` | Returns only projects created within that range |
| TC-HIST-03 | Bloc | `bloc_test` | `HistoryBloc` idle | `HistoryPageRequested(page: 1)` fired | Emits `[HistoryLoading, HistoryLoaded(20 items, hasMore: true)]` |
| TC-HIST-04 | Bloc | `bloc_test` | `HistoryBloc` with 20 items loaded | `HistoryPageRequested(page: 2)` fired | Emits `[HistoryLoadingMore, HistoryLoaded(40 items total)]` |
| TC-HIST-05 | Widget | `flutter_test` | History screen, swipe-left on a card, confirm delete | — | Repository `deleteProject` called once with correct `project_id`; card removed from list |
| TC-HIST-06 | Widget | `flutter_test` | History screen, empty list | — | Empty-state illustration + "Start Recording" CTA visible, tapping it navigates to Studio Home |
| TC-HIST-07 | Widget | `flutter_test` | History screen, repository throws on fetch | — | Full-screen error state + "Retry" button; tapping Retry re-fires the fetch event |

---

## 7. Notifications

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-NOTIF-01 | Unit | `flutter_test` | An FCM data payload `{"project_id": "abc-123"}` | `ParseNotificationPayloadUseCase.call()` | Returns `NotificationTarget(projectId: "abc-123")` |
| TC-NOTIF-02 | Unit | `flutter_test` | A malformed payload with no `project_id` | `ParseNotificationPayloadUseCase.call()` | Returns `Left(InvalidPayloadFailure)`, no crash |
| TC-NOTIF-03 | Integration | `integration_test` | App backgrounded, a test push received (simulated) | User taps the OS notification | App resumes and deep-links to Content Dashboard for the correct project |
| TC-BACKEND-NOTIF-01 | Backend | `pytest` | Valid `fcm_token`, `title`, `body`, `project_id` | POST `/api/v1/notify` | Firebase Admin `send()` called once with matching `Message` object (mocked) |

---

## 8. Settings

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-SET-01 | Bloc | `bloc_test` | `SettingsBloc` with Dark theme active | `ThemeToggled` event | Emits `[SettingsState(theme: Light)]`; persisted value confirmed via mocked local storage `write` call |
| TC-SET-02 | Bloc | `bloc_test` | `SettingsBloc` idle | `DefaultToneChanged("executive")` event | Emits updated state; repository `updateProfile` called with `default_tone: "executive"` |
| TC-SET-03 | Widget | `flutter_test` | Settings screen, "Sign Out" tapped | — | Confirmation dialog appears; confirming fires `AuthSignOutRequested` |

---

## 9. Admin Panel

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-ADMIN-01 | Unit | `flutter_test` | A logged-in user with `is_admin = false` | Route guard evaluated for `/admin/dashboard` | Redirects to "Access Denied" state, does not render Admin Dashboard |
| TC-ADMIN-02 | Unit | `flutter_test` | A logged-in user with `is_admin = true` | Route guard evaluated for `/admin/dashboard` | Allows navigation, renders Admin Dashboard |
| TC-ADMIN-03 | Bloc | `bloc_test` | `AdminStatsBloc` idle | `AdminStatsRequested` fired, mocked view returns data | Emits `[AdminStatsLoading, AdminStatsLoaded(totalUsers, generationsToday, errorRate)]` |
| TC-ADMIN-04 | Widget | `flutter_test` | Admin Dashboard, error rate = 7% | — | Error-rate KPI card renders in `error` tint (per >5% threshold rule) |
| TC-ADMIN-05 | Widget | `flutter_test` | Admin Users Table, search "qaswar" | — | Table filters to matching rows only, client-side or via debounced server query |
| TC-BACKEND-ADMIN-01 | Backend | `pytest` (Supabase RLS test) | A non-admin user's JWT | `SELECT * FROM admin_daily_stats` via Supabase client | Query is rejected by RLS (policy scoped to admins only, even though the view itself has no direct RLS — access via a `security definer` function scoped to admins) |

---

## 10. Cross-Cutting / Non-Functional Test Cases

| ID | Layer | Tool | Given | When | Then |
|---|---|---|---|---|---|
| TC-NFR-01 | Backend | `pytest` (mock inspection) | A generation request | Backend processes it | `client.models.generate_content` is called **exactly once** for the text/JSON output (asserts NFR-01 — no multiple sequential calls) |
| TC-NFR-02 | Integration | `integration_test` + device profiling | App cold-launched on a mid-range test device | Time from process start to first interactive frame measured | ≤ 2.5 seconds (NFR-02) |
| TC-NFR-03 | Manual/CI | `flutter build apk --analyze-size` | Release build produced | Size report inspected | Per-ABI APK ≤ 20MB (NFR-03) |
| TC-NFR-04 | Unit | `mocktail` | Gemini free-tier limit simulated (mocked 429 from Google) | Generation attempted | `GenerationBloc` emits a distinct `GenRateLimited` state (not a generic failure), UI shows "High demand, try again shortly" (NFR-04) |
| TC-NFR-05 | Widget | `flutter_test` | Auth token write attempted | — | Assert the call target is `FlutterSecureStorage`, never `SharedPreferences`, via a static-analysis-style test double check (NFR-05) |
| TC-NFR-06 | Backend | Manual Supabase RLS test suite | User A's JWT | Attempts `SELECT * FROM projects WHERE user_id = <User B's id>` | Returns zero rows (RLS blocks cross-user reads) (NFR-06) |
| TC-NFR-07 | Backend | `pytest` | A file with spoofed `Content-Type: video/mp4` but actual executable bytes | POST `/api/v1/generate-from-upload` | Server-side validation (magic-byte check, not just header) rejects with 415 (NFR-07) |
| TC-NFR-08 | Widget/Integration | `integration_test` | Backend simulated as cold (first health check takes >20s) | User starts a generation | UI shows "waking up the studio..." sub-state, not a raw timeout error, before normal progress resumes (NFR-08) |
| TC-NFR-09 | Widget | `flutter_test` (accessibility) | Any primary CTA button rendered | — | Tap target height/width both ≥ 44dp; `Semantics` label present and non-empty (NFR-09) |
| TC-NFR-10 | Static | `flutter analyze` + custom lint | Any hardcoded user-facing string added directly in a widget (not via the strings/localization layer) | CI lint run | Fails the build (enforces NFR-10's localization-ready structure) |
| TC-NFR-11 | Integration | `integration_test` | Device airplane mode toggled on mid-session | Any network-dependent screen active | No-Internet Screen (Screen 15) overlays within 2s; toggling airplane mode off auto-dismisses it (NFR-11) |
| TC-NFR-12 | Backend | Manual quota audit (monthly) | Live usage logs | Monthly review performed | Gemini daily calls, Supabase storage/DB size, and Render hours all remain under free-tier caps (NFR-12) — logged in Admin Dashboard KPIs |

---

## 11. Golden/Visual Regression Suite (`golden_toolkit`)
- `splash_screen_dark.png`
- `auth_screen_dark.png` / `auth_screen_light.png`
- `studio_home_dark.png` (populated + empty variants)
- `content_dashboard_dark.png` (all 4 tab states)
- `refiner_chat_modal_dark.png`
- `admin_dashboard_web.png`

Run via `flutter test --update-goldens` only on an intentional design change, reviewed in PR diff — any unintentional golden diff fails CI.

## 12. CI Gate (GitHub Actions, required to merge to `main`)
1. `flutter analyze` — zero warnings
2. `flutter test --coverage` — all unit/bloc/widget tests green, coverage ≥ 80% on `domain` + `bloc` layers
3. `pytest` (backend repo) — all backend tests green
4. `flutter test integration_test/` (run on a nightly schedule, not every PR, due to emulator cost/time) — full Flow A–F pass
