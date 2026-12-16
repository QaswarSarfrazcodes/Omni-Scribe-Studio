# PRD.md — OmniScribe Studio
### Product Requirements Document
**Version:** 1.0 · **Owner:** Qaswar Sarfraz (Solo Developer) · **Status:** Locked for build

---

## 1. Product Overview

**Name:** OmniScribe Studio
**Tagline:** *"Your Multimodal Mobile AI Content Studio — morph any video into viral blogs, tweets, and carousels in under 15 seconds."*

**One-line purpose:** OmniScribe Studio is a Flutter mobile app (Android + iOS) with a Flutter Web admin panel that lets a user record or upload a short video and receive, in one pass, a technical blog post, a LinkedIn post, a Twitter/X thread, timestamped chapters, and AI cover art — generated entirely on a zero-cost backend stack.

**Target users:**
- Indie developers / tech content creators who post the same demo across Dev.to, LinkedIn, and X
- Students and freelancers building a personal brand who don't have 4–6 hours per video for manual repurposing
- Solo founders who record product update videos and need instant multi-channel copy

**Problem being solved:** Turning one video into blog + social copy is manual, slow (4–6 hrs), and requires separate tools (transcription tool + writing + image tool). OmniScribe Studio compresses this into one recording → one tap → all outputs, running on entirely free-tier infrastructure so it costs the developer $0/month to operate.

---

## 2. Platform Scope

| Item | Decision |
|---|---|
| Mobile platforms | Android + iOS (Flutter, single codebase) |
| Admin panel | Flutter Web (same codebase, responsive layout, role-gated) |
| Min Android version | Android 8.0 (API 26) — widest reach, matches free-tier user base assumption |
| Min iOS version | iOS 13.0 |
| Backend hosting | Render.com (or Hugging Face Spaces Docker) — 750 free hrs/month |
| AI provider | Google AI Studio — Gemini 2.0 Flash (free tier, 1,500 req/day) |
| Image generation | Pollinations AI (Flux.1 / SDXL, unlimited free) |
| Database/Auth/Storage | Supabase free tier |
| Push notifications | Firebase Cloud Messaging (free) |
| Team | Solo developer; screen mockups via Stitch/Figma AI |

---

## 3. Goals & Success Criteria

**"Done" for MVP means:**
1. A user can sign up (email/password or Google), record/upload/paste a video, and receive all 5 output types (blog, LinkedIn post, Twitter thread, timestamps, cover art) in under 20 seconds on a stable connection.
2. Every generated asset can be copied or shared with one tap.
3. The admin panel lets the developer view registered users, generation volume, and error logs — without needing to touch Supabase directly.
4. Zero recurring infrastructure cost at MVP usage levels (≤ 1,500 Gemini calls/day, ≤ 500MB Supabase DB, ≤ 750 backend hrs/month).
5. App size ≤ 20 MB per ABI split; cold start ≤ 2.5s on a mid-range Android device.

**"Working well" means:**
- < 2% generation failure rate under normal network conditions
- 4★+ hypothetical Play Store rating bar (crash-free sessions ≥ 99%)
- Refiner chat produces a usably different draft within 2 turns

---

## 4. Features List

### MVP (v1.0 — must ship)
- Email/Password + Google Sign-In (Supabase Auth)
- Studio Home: Record video / Upload file / Paste URL
- Video trimmer & preview before generation
- Single-pass Gemini 2.0 Flash generation: blog (markdown), LinkedIn post, Twitter thread, timestamps — via one structured JSON response
- Pollinations AI cover art generation (async, non-blocking)
- Content Dashboard with 4 tabs (Blog / LinkedIn / Twitter / Chapters)
- Copy-to-clipboard and native share (`share_plus`) on every asset
- Synchronized video player + tappable transcript/timestamps
- Multi-Agent Refiner Chat (critic + updater prompts against Gemini)
- Projects History & Archive (list, search, delete)
- Settings: theme (dark default / light), default tone selector, account info, sign out
- Push notification: "Your content is ready" (FCM) when generation completes in background
- Flutter Web Admin Panel: login (admin role only), user list, generation volume chart, error log viewer

### Nice-to-have (v1.x)
- AI background music suggestion (manual free alternative to Google Flow Music, since that requires paid AI Pro — e.g. link out to royalty-free libraries)
- Multi-language output (Urdu/English toggle for generated copy)
- Export blog directly to Dev.to / Hashnode via their public APIs
- Batch processing (queue multiple videos)

### v2 (explicitly out of MVP scope)
- Apple Sign-In (flagged below as a store requirement once iOS ships — see Open Questions)
- In-app video editing beyond trim (filters, captions burned into video)
- Team/workspace accounts (multi-user collaboration on one project)
- Paid tier / subscription billing

---

## 5. Monetization Model
**MVP:** Free, no monetization — the entire point of the zero-cost stack is to validate the product without billing infrastructure. Monetization (subscription via RevenueCat, or usage-based credits) is a v2+ decision once free-tier limits (1,500 Gemini calls/day shared across all users) are actually being approached.

---

## 6. Screens List (summary — full UI/UX spec in `screens.md`)

**Onboarding / Auth**
1. Splash Screen — session check, branded loader
2. Onboarding Carousel — 3 slides explaining value prop (first launch only)
3. Auth Screen — Email/Password + Google Sign-In, toggle Sign Up/Login

**Core Mobile Flow**
4. Studio Home Screen — Record / Upload / Paste URL + Recent Projects
5. Video Trimmer & Preview Modal
6. AI Processing Screen — multi-stage progress
7. Content Dashboard (4 tabs: Blog, LinkedIn, Twitter, Chapters)
8. Synchronized Video Player Screen
9. Multi-Agent Refiner Chat (modal bottom sheet)
10. Projects History & Archive Screen
11. Project Detail Screen (re-open a saved project's dashboard)
12. Settings Screen
13. Profile / Account Screen
14. Notification Center Screen (in-app list of past push notifications)
15. Error / No-Internet Screen (full-screen state, retry action)

**Admin Panel (Flutter Web)**
16. Admin Login Screen
17. Admin Dashboard — KPIs (total users, generations today, error rate)
18. Admin Users Table Screen
19. Admin Generation Logs Screen
20. Admin Error Logs Screen

Every screen above has **default / loading / empty / error** states defined in `screens.md`.

---

## 7. Assumptions & Constraints
- Google AI Studio free tier (15 RPM / 1,500 req/day) is assumed sufficient for MVP user volume (single-digit to low-hundreds of daily active users). If exceeded, generation queues gracefully with a "high demand, try again shortly" state rather than failing silently.
- Video length is capped at 60 seconds server-side for MVP to keep single-pass Gemini calls fast and within free-tier token/time limits.
- "Paste YouTube/TikTok URL" ingestion depends on the backend being able to fetch/stream that URL to Gemini via `Part.from_uri` — for platforms that block this, MVP falls back to "download not supported, please upload the file directly" messaging.
