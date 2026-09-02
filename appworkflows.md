# appworkflows.md — OmniScribe Studio
### App Workflows, Navigation Map & Development Workflow

---

## 1. User Flow / Navigation Map

### Flow A — First Launch → Signup → First Generation
```
Splash Screen
  → (no session) Onboarding Carousel (3 slides, first-launch only)
  → Auth Screen (Sign Up tab)
      → enters email/password OR taps "Continue with Google"
      → Supabase creates auth.users row → trigger creates profiles row
  → Studio Home Screen
      → taps "Record Video"
  → Device Camera (native) → returns video file
  → Video Trimmer & Preview Modal
      → adjusts trim handles → taps "Forge Content"
  → AI Processing Screen (Uploading → Analyzing → Writing → Designing Cover → Done)
  → Content Dashboard (auto-opens Blog tab)
```

### Flow B — Returning User → Reopen Past Project
```
Splash Screen → (session valid) → Studio Home Screen
  → taps a Recent Project card OR goes to Projects History & Archive Screen
  → Project Detail Screen → Content Dashboard (loads saved generated_assets)
```

### Flow C — Refine a Draft
```
Content Dashboard → taps floating "Refine with AI" button
  → Multi-Agent Refiner Chat Modal opens (bottom sheet)
      → user types "make it punchier" → sends
      → critic_agent evaluates → updater_agent rewrites → streamed back
      → user taps "Accept" → generated_assets.version += 1, dashboard tab re-renders
      OR taps "Discard" → modal stays open for another attempt
```

### Flow D — Push Notification Deep Link
```
Backend finishes async generation while app is backgrounded
  → Firebase Admin sends FCM push "Your content is ready 🎉"
  → user taps notification (OS tray)
  → go_router deep link → Content Dashboard for that project_id
```

### Flow E — Admin Panel (Web)
```
Admin visits web URL → Admin Login Screen (Supabase email/password only, no Google for admin)
  → is_admin check passes → Admin Dashboard
      → Users tab → Admin Users Table Screen
      → Logs tab → Admin Generation Logs Screen / Admin Error Logs Screen
  → is_admin check fails → redirected to "Access Denied" state, signed out
```

### Flow F — No Internet
```
Any screen requiring network → connectivity_plus detects offline
  → Error / No-Internet Screen overlays (full screen, retry button)
  → connectivity restored → auto-dismiss, resume last action
```

---

## 2. Development Workflow (Phase-by-Phase, TDD)

Since this project follows **test-driven development**, every phase below follows the same inner loop: **write a failing test → write minimum code to pass → refactor**, before moving to the next feature.

### Phase 0 — Requirements Sign-off (this documentation set)
Deliverables: `prd.md`, `srs.md`, `trd.md`, `techstack.md`, `db.md`, `screens.md` — all confirmed before any code.

### Phase 1 — Project Scaffolding
- `flutter create omniscribe_studio`
- Set up Clean Architecture folder structure (`core/`, `features/`)
- Configure `get_it` + `injectable` DI, `go_router` route table (empty pages as placeholders)
- Set up `flutter_lints`, CI pipeline (GitHub Actions running `flutter test`)
- **TDD gate:** a trivial widget test + a `bloc_test` scaffold must pass in CI before Phase 2 starts

### Phase 2 — Backend & DB Setup
- Create Supabase project, run schema from `db.md`, verify RLS policies with test queries
- Scaffold FastAPI backend per `ai_and_backend_setup.md`, deploy skeleton to Render
- **TDD gate:** Pytest tests for `/api/v1/health` and request/response Pydantic model validation pass first

### Phase 3 — Auth Feature
- Write `AuthRepository` interface + failing unit tests for `login`, `signUp`, `signOut`, `resetPassword` use cases
- Implement `SupabaseAuthDataSource` to make tests pass
- Build Auth Screen UI against a `AuthBloc` unit-tested via `bloc_test`
- **TDD gate:** 100% of auth use-case tests green, widget test for validation errors green

### Phase 4 — Studio Home & Input (Record/Upload/URL)
- Failing tests for `PickVideoUseCase`, `ValidateVideoUseCase` (size/duration limits) first
- Implement camera/file picker integration
- Build Studio Home UI + Recent Projects horizontal list

### Phase 5 — Trim, Generate, Processing Screen
- Failing tests for `GenerationBloc` state transitions (Idle→Uploading→Analyzing→Writing→Success/Failure)
- Implement Dio calls to backend generation endpoints (mocked in tests via `mocktail`)
- Build Trimmer modal + AI Processing Screen UI

### Phase 6 — Content Dashboard
- Failing tests for markdown rendering edge cases (empty blog, malformed JSON field)
- Implement 4-tab dashboard, copy/share actions, character counter logic (unit-tested)

### Phase 7 — Synchronized Video Player
- Failing tests for timestamp-to-seek mapping logic
- Implement `chewie` + tap-to-seek transcript list

### Phase 8 — Refiner Chat
- Failing tests for `RefinerBloc` (send → critic → updater → accept/discard)
- Implement chat modal UI + backend `/api/v1/refine` integration

### Phase 9 — Projects History & Archive
- Failing tests for search/filter logic on a fake project list
- Implement History screen + Project Detail screen

### Phase 10 — Notifications
- Failing tests for FCM payload parsing → deep link route resolution
- Implement `firebase_messaging` background/foreground handlers

### Phase 11 — Settings & Admin Panel
- Failing tests for theme persistence, tone selection
- Implement Settings screen
- Build Admin Panel feature module (web-only), failing tests for `is_admin` route guard first

### Phase 12 — Integration Testing & QA Pass
- Full `integration_test` suite covering Flow A–F end-to-end (see `testcases.md`)
- Manual device testing (low-end Android, iOS simulator)
- Performance pass against `performance-tricks.md` checklist (app size, cold start, memory)

### Phase 13 — Store Submission
- Generate signing keys, store listing assets
- Submit Android to Play Store (internal testing track first)
- Submit iOS to TestFlight (after Apple Sign-In added per SRS Open Questions)

### Phase 14 — Release & Post-Launch Monitoring
- Promote to production track
- Monitor Admin Dashboard error rate + Gemini free-tier quota usage daily
- Triage v1.x nice-to-have backlog based on real usage

---

## 3. Team & Deliverable Handoff

Since this is a **solo developer project using Stitch/Figma AI for mockups**, both checklists below are owned by the same person (Qaswar), but kept separate so the "designer hat" and "developer hat" work don't get mixed:

**Designer deliverables (Stitch/Figma AI output needed before Phase 4+ UI work):**
- Screen-by-screen visual mockups for all 20 screens in `screens.md`, matching the OLED dark theme (`#0B0F19`) + accent palette
- Exported design tokens: color hex values, spacing scale, corner radius, elevation/shadow values
- App icon + splash screen artwork
- Empty-state and error-state illustrations (used across History, Dashboard, No-Internet screens)

**Developer requirements needed before coding each feature:**
- Finalized screen mockup for that feature (from Stitch)
- Relevant section of `db.md` schema already migrated to the live Supabase project
- Relevant API contract section from `trd.md` implemented and deployed on Render (even as a stub) so the Flutter side can integrate against a real endpoint, not just mocks
