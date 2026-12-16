# SRS.md — OmniScribe Studio
### Software Requirements Specification
**Version:** 1.0 · Traceable to `prd.md` features

---

## 1. Functional Requirements

### Auth (FR-1x)
- **FR-10**: The system shall allow a new user to register with email + password (min 8 chars, 1 number, 1 letter).
- **FR-11**: The system shall allow login via Google Sign-In (Supabase OAuth) on Android and iOS.
- **FR-12**: The system shall show inline validation errors for invalid email format or weak password before submission.
- **FR-13**: The system shall persist the session using Supabase's secure token storage (`flutter_secure_storage`) so the user is not asked to re-login on app relaunch.
- **FR-14**: The system shall allow the user to sign out from Settings, clearing the local session and cached project list.
- **FR-15**: The system shall allow password reset via email (Supabase magic link).

### Studio Home / Input (FR-2x)
- **FR-20**: The system shall let the user record a video directly via device camera, capped at 60 seconds.
- **FR-21**: The system shall let the user pick a video file from device storage (`file_picker`), rejecting files over 200MB with an inline error.
- **FR-22**: The system shall let the user paste a YouTube or TikTok URL as an alternative input source.
- **FR-23**: The system shall show the 5 most recent projects as horizontally scrollable cards on Studio Home.
- **FR-24**: If the pasted URL is invalid or unsupported, the system shall show "This link isn't supported yet — please upload the file directly" without crashing.

### Trim & Generate (FR-3x)
- **FR-30**: The system shall show a trim bar allowing the user to select a start/end point within the recorded/uploaded video before submission.
- **FR-31**: The system shall upload the trimmed video (or forward the URL) to the backend `/api/v1/generate-from-upload` or `/api/v1/generate-from-url` endpoint on tapping "Forge Content."
- **FR-32**: The system shall display a multi-stage progress indicator (Uploading → Analyzing → Writing → Designing Cover → Done) while awaiting the backend response.
- **FR-33**: The system shall time out and show a retry option if the backend does not respond within 45 seconds.
- **FR-34**: The system shall request a single structured JSON response from Gemini containing blog, LinkedIn post, Twitter thread array, timestamps array, and an image prompt, in exactly one model call (per NFR-01).

### Content Dashboard (FR-4x)
- **FR-40**: The system shall render the blog markdown with syntax-highlighted code blocks using `flutter_markdown` + a code theme.
- **FR-41**: The system shall provide a "Copy" button on each of the 4 tabs (Blog, LinkedIn, Twitter, Chapters) that copies the tab's full content to clipboard.
- **FR-42**: The system shall show a live character counter on the LinkedIn tab (LinkedIn's 3,000-char post limit).
- **FR-43**: The system shall render the Twitter thread as numbered cards (1/N, 2/N...) with a "Copy Thread" action that joins tweets with a visual separator for pasting.
- **FR-44**: The system shall render Chapters as a tappable list; tapping a timestamp shall seek the synchronized video player to that time.
- **FR-45**: The system shall display the AI-generated cover art with a "Regenerate Cover" action that re-calls the Pollinations endpoint with the same image prompt (new seed).

### Refiner Chat (FR-5x)
- **FR-50**: The system shall open a bottom-sheet chat modal from the Content Dashboard allowing free-text refinement requests (e.g., "make it shorter").
- **FR-51**: The system shall send the current draft + user's request to the backend agent gateway and stream back the critic/updater response.
- **FR-52**: The system shall let the user Accept (overwrite current draft) or Discard (keep original) the refined version.
- **FR-53**: The system shall retain the last 5 refiner turns per project as chat history, visible on reopening the modal.

### Projects & History (FR-6x)
- **FR-60**: The system shall persist every generated project (video ref, blog, LinkedIn, Twitter, timestamps, cover URL) to Supabase under the authenticated user's `user_id`.
- **FR-61**: The system shall list all past projects with title, date, and thumbnail on the History screen, newest first.
- **FR-62**: The system shall allow search-by-title and filter-by-date-range on the History screen.
- **FR-63**: The system shall allow deleting a project, which also deletes its row in `generated_assets` and its file in Supabase Storage (cascade).

### Notifications (FR-7x)
- **FR-70**: The system shall send an FCM push notification "Your content is ready 🎉" when a backend-processed generation completes while the app is backgrounded.
- **FR-71**: Tapping the notification shall deep-link directly to that project's Content Dashboard.

### Settings (FR-8x)
- **FR-80**: The system shall allow switching between Dark (default) and Light theme, persisted locally.
- **FR-81**: The system shall allow selecting a default tone (Developer / Casual / Executive) applied to future generations' prompt context.

### Admin Panel (FR-9x)
- **FR-90**: The system shall restrict admin panel access to users flagged `is_admin = true` in `profiles`.
- **FR-91**: The system shall display total users, generations today, and 24h error rate as KPI cards on the Admin Dashboard.
- **FR-92**: The system shall display a paginated, searchable table of all users (email, signup date, project count).
- **FR-93**: The system shall display a log of the last 200 generation requests with status (success/failed) and latency.

---

## 2. Non-Functional Requirements

- **NFR-01 (Performance):** Blog + LinkedIn + Twitter + timestamps shall be generated in a single Gemini inference call using `response_mime_type="application/json"` — never multiple sequential calls per project.
- **NFR-02 (Performance):** App cold start shall be ≤ 2.5s on a mid-range device (4GB RAM, Snapdragon 6-series equivalent).
- **NFR-03 (Performance):** Release APK size shall be ≤ 20MB per architecture split (`--split-per-abi`).
- **NFR-04 (Reliability):** The system shall degrade gracefully (queued/retry state) rather than crash when the Gemini free-tier rate limit (15 RPM) is hit.
- **NFR-05 (Security):** Auth tokens shall never be stored in plaintext SharedPreferences — use `flutter_secure_storage` only.
- **NFR-06 (Security):** All Supabase tables shall have Row Level Security enabled; a user shall only be able to read/write their own `projects` and `generated_assets` rows.
- **NFR-07 (Security):** The backend shall validate uploaded file MIME type and size server-side (not trust the client) before forwarding to Gemini.
- **NFR-08 (Availability):** Backend cold-starts on Render's free tier (spin-down after inactivity) shall be masked by an app-side "waking up the studio..." loading state rather than a raw timeout error.
- **NFR-09 (Accessibility):** All interactive elements shall have a minimum 44x44dp tap target and support screen readers via semantic labels.
- **NFR-10 (Localization):** MVP ships English-only; all user-facing strings shall be routed through a single strings file (`app_localizations` structure) so a language can be added later without code changes.
- **NFR-11 (Offline):** The system shall detect no-connectivity via `connectivity_plus` and show a dedicated no-internet screen rather than a spinner that never resolves — matching the "always-online, no offline handling" MVP decision (read-only cached list of prior project titles may still render).
- **NFR-12 (Cost):** The system shall stay within all free-tier quotas (Gemini 1,500 req/day, Supabase 500MB/1GB storage, Render 750 hrs/month, FCM unlimited) at MVP scale — no paid tier shall be silently triggered.

---

## 3. Data Model

See `db.md` for full schema DDL. Entity summary:

- **profiles** (1) ←→ (many) **projects** ←→ (many) **generated_assets** (1:1 in MVP, modeled as 1:many for future multi-version support)
- **profiles** has `is_admin boolean` for admin-panel gating
- **refiner_messages** (many) → **projects** (1): chat history per project
- **notifications_log** (many) → **profiles** (1): sent push history, for the in-app Notification Center

---

## 4. Logic & Business Rules

| Rule | Governs |
|---|---|
| Single role for mobile users; `is_admin` flag distinguishes admin panel access — no other role tiers in MVP | FR-90 |
| Video ≤ 60s and ≤ 200MB, else rejected client-side before upload | FR-20, FR-21 |
| Generation is one atomic Gemini call; partial JSON (missing a field) triggers a full retry, not a partial render | FR-34, NFR-01 |
| Refiner chat history capped at 5 turns per project to keep prompt context small (free-tier token economy) | FR-53 |
| Project deletion cascades to `generated_assets`, `refiner_messages`, and the Storage object — no orphaned rows/files | FR-63 |
| Push notification fires only if app was backgrounded at generation completion; foreground completion just updates UI directly (no duplicate notification) | FR-70 |
| Cover art regeneration re-uses the stored `image_prompt`, never re-runs the full Gemini analysis (cost control) | FR-45 |

## 5. Open Questions / Assumptions
- Apple Sign-In is deferred (per PRD v2) — flagged that Apple App Store guidelines require it if any other social login ships on iOS; must be resolved before iOS App Store submission, not before Android launch.
- Exact Render.com vs Hugging Face Spaces choice is left to `ai_and_backend_setup.md`'s deployment step — both fit the zero-cost constraint.
