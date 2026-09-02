# screens.md — OmniScribe Studio
### Full Screen-by-Screen UI/UX Specification (all 20 screens)

---

## 0. Global Design System (applies to every screen below)

### Color Scheme — "Holographic OLED Dark" (default theme)
| Token | Hex | Usage |
|---|---|---|
| `bgPrimary` | `#0B0F19` | Screen background (true OLED-friendly near-black navy) |
| `bgSurface` | `#141926` | Cards, sheets, modals |
| `bgSurfaceElevated` | `#1C2233` | Elevated cards (active tab, selected item) |
| `accentPrimary` | `#7C5CFF` | Primary CTA buttons, active tab indicator, links (holographic violet) |
| `accentSecondary` | `#00E0C6` | Secondary accents, success states, AI "thinking" glow (holographic teal) |
| `accentGradient` | `linear-gradient(135deg, #7C5CFF, #00E0C6)` | Splash glow, hero CTA ("Forge Content"), progress rings |
| `textPrimary` | `#F5F6FA` | Headings, primary body text |
| `textSecondary` | `#9AA1B5` | Captions, timestamps, placeholders |
| `border` | `#252B3D` | Card borders, dividers |
| `error` | `#FF5C7A` | Error states, destructive actions |
| `warning` | `#FFB74D` | Rate-limit / retry states |
| `success` | `#4ADE80` | Completed generation, saved confirmations |

### Light Theme (Settings toggle)
| Token | Hex |
|---|---|
| `bgPrimary` | `#FAFAFC` |
| `bgSurface` | `#FFFFFF` |
| `textPrimary` | `#14161F` |
| `textSecondary` | `#6B7280` |
| `accentPrimary` | `#6D3FFF` |
| `accentSecondary` | `#00B39E` |

### Typography (via `google_fonts`)
| Style | Font | Size/Weight | Usage |
|---|---|---|---|
| Display | Space Grotesk | 28sp / Bold | Splash logo, onboarding headlines |
| H1 | Space Grotesk | 22sp / SemiBold | Screen titles |
| H2 | Space Grotesk | 18sp / SemiBold | Section headers, card titles |
| Body | Inter | 15sp / Regular | Paragraphs, descriptions |
| Caption | Inter | 12sp / Medium | Timestamps, metadata |
| Code | JetBrains Mono | 13sp / Regular | Blog code blocks |

### Spacing & Shape
- Base spacing unit: **8dp** (4/8/16/24/32 scale)
- Card corner radius: **16dp**
- Button corner radius: **12dp** (pill-shaped for primary CTAs: **28dp**)
- Standard screen horizontal padding: **20dp**
- Elevation: flat design with subtle `1dp` borders (`border` token) instead of heavy shadows, consistent with the OLED holographic aesthetic; primary CTA buttons use a soft `accentGradient` glow shadow (`blur: 24, opacity: 0.35`)

### Iconography
`lucide_icons` (via a Flutter port) or Material Symbols Outlined at 24dp default, 20dp inline — line-style icons matching the "holographic" tech aesthetic, never filled/glyph style except for the active bottom-nav icon.

### Universal States (apply to every data-driven screen unless noted)
| State | Treatment |
|---|---|
| **Loading** | `shimmer` skeleton matching the final layout's card shapes — never a bare centered spinner for list/content screens (spinner reserved for full-screen blocking actions like auth) |
| **Empty** | Centered illustration (Stitch-generated, on-brand) + H2 headline + Body sub-text + a primary CTA relevant to that screen |
| **Error** | Centered `error`-tinted icon + short message + "Retry" secondary button |
| **Success** | `success`-tinted toast/snackbar, 2s auto-dismiss, top or bottom per platform convention |

---

## MOBILE APP SCREENS

---

### Screen 1 — Splash Screen
**Purpose:** Brand moment + session check (routes to Onboarding, Auth, or Studio Home)

**Features:** Native splash (instant paint) → animated logo handoff → silent Supabase session check → auto-navigate within ≤1.5s

**Layout:** Full-bleed `bgPrimary`, centered logo mark with a subtle `accentGradient` pulsing glow (Lottie, ≤ 200KB), app name in Display style below, no interactive elements.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| — | *(none — non-interactive screen)* | — | — | Auto-navigates after session check |

**Colors:** `bgPrimary` background, `accentGradient` glow, `textPrimary` logotype.
**States:** Loading only (this screen IS the loading state for the whole app); no empty/error variant — a failed session check silently routes to Auth Screen.

---

### Screen 2 — Onboarding Carousel (first launch only)
**Purpose:** Explain the value prop in 3 swipeable slides before Auth

**Features:** 3 slides — (1) "Record once, publish everywhere" (2) "AI writes your blog, LinkedIn & Twitter in one pass" (3) "Cover art generated automatically" — swipeable `PageView`, dot indicator, Skip link

**Layout:** Full-bleed illustration (top 60%) + Display headline + Body sub-text (bottom 40%), dot page indicator above CTA row.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Skip" | Text button, `textSecondary`, top-right | — | Navigate → Auth Screen |
| 2 | "Next" | Filled pill, `accentPrimary`, bottom-right | `chevron_right` (trailing) | Advance `PageView` to next slide |
| 3 | "Get Started" (slide 3 only, replaces "Next") | Filled pill, `accentGradient` background | `arrow_right` | Navigate → Auth Screen (Sign Up tab) |

**Colors:** `bgPrimary` background, slide illustrations in `accentPrimary`/`accentSecondary` duotone.
**States:** No loading/error/empty — purely static content, shown once (flag persisted via `shared_preferences`/Isar).

---

### Screen 3 — Auth Screen
**Purpose:** Sign up / Log in via Email+Password or Google

**Features:** Segmented Sign Up / Log In toggle, email field, password field (with visibility toggle), Google Sign-In button, "Forgot password?" link, inline validation (FR-12)

**Layout:** Logo mark top, segmented control below, form fields, primary auth button, divider "or", Google button, footer link to toggle mode.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Sign Up" / "Log In" (segmented tabs) | Segmented control, active = `accentPrimary` fill | — | Toggles form mode (Sign Up fields include full name) |
| 2 | "Create Account" / "Log In" (primary CTA) | Filled pill, `accentGradient`, full-width | — | Submits form → Supabase Auth → on success, navigate → Studio Home |
| 3 | "Continue with Google" | Outlined pill, `bgSurface` fill, `border` outline | Google "G" logo | Triggers Supabase Google OAuth flow |
| 4 | "Forgot password?" | Text link, `accentSecondary`, right-aligned under password field | — | Opens password-reset email dialog |
| 5 | Password visibility toggle | Icon button, inline in password field | `eye` / `eye_off` | Toggles `obscureText` |
| 6 | Footer toggle ("Don't have an account? Sign Up") | Text link, `textSecondary` + `accentPrimary` highlight | — | Switches segmented control mode |

**Colors:** `bgPrimary` background, form fields on `bgSurface` with `border` outline, focus state ring in `accentPrimary`.
**States:** Loading (primary button shows inline spinner, disabled), Error (red inline text under offending field + shake animation on submit failure), Empty n/a.

---

### Screen 4 — Studio Home Screen
**Purpose:** Main hub — start a new generation or resume a recent one

**Features:** 3 large action cards (Record / Upload / Paste URL), Recent Projects horizontal scroll (max 5), greeting header with avatar, bottom navigation

**Layout:** Top app bar (avatar + greeting "Hey, Qaswar 👋" + notification bell icon), 3 stacked/grid action cards, "Recent Projects" section header + horizontal `ListView`, bottom nav bar (Home / History / Settings).

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "🔴 Record Video" (card) | Elevated card, `bgSurfaceElevated`, red accent dot | `video_camera` | Opens device camera → Video Trimmer Modal |
| 2 | "📁 Upload File" (card) | Elevated card, `bgSurfaceElevated` | `upload_cloud` | Opens `file_picker` → Video Trimmer Modal |
| 3 | "🔗 Paste URL" (card) | Elevated card, `bgSurfaceElevated` | `link` | Opens inline text field dialog for YouTube/TikTok URL |
| 4 | Notification bell (top bar) | Icon button, badge dot if unread | `bell` | Navigate → Notification Center Screen |
| 5 | Avatar (top bar) | Circular image button | — | Navigate → Profile / Account Screen |
| 6 | Recent project card (tap) | Card, thumbnail + title + date | — | Navigate → Project Detail Screen (that project) |
| 7 | Bottom nav: Home / History / Settings | Bottom nav bar, active = `accentPrimary` icon+label | `home` / `folder` / `settings` | Switches root tab |

**Colors:** `bgPrimary` background, action cards `bgSurfaceElevated` with a thin `accentPrimary` left-border accent on the Record card (primary action emphasis).
**States:** Loading (Recent Projects shows 3 shimmer cards), Empty (Recent Projects section shows "No projects yet — forge your first one above" sub-text, no illustration needed since action cards are already the primary content), Error n/a (this screen has no network-dependent critical path besides the Recent Projects strip, which fails silently to empty state).

---

### Screen 5 — Video Trimmer & Preview Modal
**Purpose:** Trim the selected/recorded video before sending for generation

**Features:** Video preview player, draggable trim handles (start/end), duration label, tone selector chip row (Developer/Casual/Executive, defaults to Settings preference)

**Layout:** Bottom sheet modal (80% screen height), video preview top, trim scrubber bar below with draggable handles, tone chip row, primary CTA pinned bottom.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Play/Pause (video preview) | Circular icon button, `accentPrimary` fill, centered overlay | `play` / `pause` | Toggles video preview playback |
| 2 | Tone chips ("Developer" / "Casual" / "Executive") | Chip group, selected = `accentPrimary` fill | — | Sets tone for this generation |
| 3 | "✨ Forge Content" (primary CTA) | Filled pill, `accentGradient`, full-width, glow shadow | `sparkles` | Uploads trimmed video → navigate → AI Processing Screen |
| 4 | Close (top-right of sheet) | Icon button, `textSecondary` | `x` | Dismiss modal, discard selection |

**Colors:** `bgSurface` sheet background over a dimmed `bgPrimary` scrim, trim handles in `accentSecondary`, selected region overlay tinted `accentPrimary` at 20% opacity.
**States:** Error (video fails to load in player → inline error + "Choose Different Video" button), no loading/empty states (this screen only appears once a video is already selected).

---

### Screen 6 — AI Processing Screen
**Purpose:** Show multi-stage generation progress, mask backend latency (including Render cold-start)

**Features:** Animated radar/pulse visual, sequential stage labels with checkmarks (Uploading → Analyzing → Writing → Designing Cover → Done), cancel option, "waking up the studio" sub-state for cold starts

**Layout:** Full-screen, centered animated glow orb (Lottie, `accentGradient`), vertical stage list below with icons that fill in as each stage completes, cancel link at bottom.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Cancel" | Text button, `textSecondary`, bottom-centered | — | Aborts request, navigate back → Studio Home |
| 2 | "Retry" (only shown on timeout/failure) | Filled pill, `accentPrimary` | `refresh_cw` | Re-submits the same generation request |

**Colors:** `bgPrimary` background, glow orb `accentGradient`, completed stage checkmarks in `success`, current stage label in `accentPrimary`, pending stages in `textSecondary`.
**States:** Loading (default — this whole screen is a loading state), Error (orb turns `error`-tinted, message "Something went wrong" + Retry button per FR-33), a distinct "waking up the studio..." caption appears if the health-check indicates a cold Render instance (see `ai_and_backend_setup.md` §6).

---

### Screen 7 — Content Dashboard (Main Hub, 4 Tabs)
**Purpose:** Present all generated assets, organized by output type

**Features:** Tabbed interface (Blog / LinkedIn / Twitter / Chapters), per-tab copy button, cover art header, floating "Refine with AI" button, share action

**Layout:** Cover art banner (top, 16:9, with "Regenerate" overlay icon), title below banner, `TabBar` (4 tabs) under an app bar with back + share icons, tab content fills remaining scroll area, floating action button bottom-right for Refiner Chat.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Back (app bar) | Icon button | `arrow_left` | Navigate back → Studio Home / History |
| 2 | Share (app bar) | Icon button | `share` | Opens native share sheet (`share_plus`) for the active tab's content |
| 3 | "Regenerate Cover" (overlay on cover art) | Icon button, semi-transparent `bgSurface` chip | `refresh_cw` | Re-calls Pollinations with stored `image_prompt` (FR-45) |
| 4 | Tab: "Blog" | Tab item, active = `accentPrimary` underline | `file_text` | Shows markdown-rendered blog with code highlighting |
| 5 | Tab: "LinkedIn" | Tab item | `linkedin` | Shows LinkedIn post + live character counter |
| 6 | Tab: "Twitter" | Tab item | `twitter` (X logo) | Shows numbered tweet cards |
| 7 | Tab: "Chapters" | Tab item | `list` | Shows tappable timestamp list |
| 8 | "Copy" (per tab, top-right of content area) | Text/icon button, `accentSecondary` | `copy` | Copies active tab's content to clipboard (FR-41) |
| 9 | "Copy Thread" (Twitter tab only) | Filled pill, `accentPrimary`, bottom of tweet list | `copy` | Joins all tweets with separator, copies to clipboard (FR-43) |
| 10 | Timestamp row (Chapters tab, tap) | List item | `play_circle` | Navigate → Synchronized Video Player, seeks to that time (FR-44) |
| 11 | "✨ Refine with AI" (FAB) | Floating circular button, `accentGradient`, glow shadow | `wand_sparkles` | Opens Multi-Agent Refiner Chat modal |

**Colors:** `bgPrimary` background, cover banner has a `bgPrimary`-to-transparent gradient overlay at the bottom edge for title legibility, active tab underline `accentPrimary`, LinkedIn character counter turns `warning` past 2800 chars and `error` past 3000.
**States:** Loading (skeleton shimmer matching tab layout while a saved project's assets load), Empty (should not normally occur post-generation; if a field is null, that tab shows "This section couldn't be generated — try Refine with AI" + FAB shortcut), Error (failed to load saved project → full-screen error + Retry).

---

### Screen 8 — Synchronized Video Player Screen
**Purpose:** Watch the source video with transcript/chapters synced to playback

**Features:** Video player (top half), interactive chapter/transcript list (bottom half) that highlights the active chapter and auto-scrolls, tap-to-seek

**Layout:** `chewie` player pinned top (fixed 16:9), scrollable chapter list below with each item showing timestamp + title, active item highlighted with `bgSurfaceElevated` background.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Back (app bar) | Icon button | `arrow_left` | Navigate back → Content Dashboard |
| 2 | Play/Pause/Seek (native `chewie` controls) | Standard `chewie` control bar, `accentPrimary` tinted progress | `play`/`pause`/scrub handle | Standard video playback control |
| 3 | Chapter list item (tap) | List item, active = `bgSurfaceElevated` + `accentPrimary` left-border | `clock` (leading) | Seeks video to that timestamp |

**Colors:** `bgPrimary` background, player controls tinted `accentPrimary`, active chapter row `accentPrimary` left-border accent.
**States:** Loading (video buffering spinner overlay on player), Error (video fails to load → inline error within player frame + Retry), Empty n/a (chapters always present if project completed successfully).

---

### Screen 9 — Multi-Agent Refiner Chat (Modal Bottom Sheet)
**Purpose:** Conversational refinement of the current draft via critic + updater agents

**Features:** Chat bubble history (last 5 turns), free-text input, target-field selector chip (which asset the request applies to), Accept/Discard actions on each AI response

**Layout:** Bottom sheet (70% height, expandable to full), chat history scroll area, target-field chip row above input, text input + send button pinned bottom.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Target chip ("Blog" / "LinkedIn" / "Twitter") | Chip group, selected = `accentPrimary` fill | — | Scopes the refinement request to that field |
| 2 | Text input field | Rounded text field, `bgSurface` | — | User types refinement request |
| 3 | Send (input field trailing) | Circular icon button, `accentPrimary` fill | `send` (arrow-up) | Sends request to `/api/v1/refine`, shows AI response bubble |
| 4 | "Accept" (on AI response bubble) | Filled small pill, `success` tinted | `check` | Overwrites current draft field, bumps `version`, closes modal, dashboard tab re-renders |
| 5 | "Discard" (on AI response bubble) | Outlined small pill, `textSecondary` | `x` | Keeps original draft, modal stays open for another attempt |
| 6 | Close (top of sheet, drag handle + X) | Icon button | `x` | Dismisses modal without changes |

**Colors:** `bgSurface` sheet, user messages right-aligned `accentPrimary`-tinted bubbles, AI messages left-aligned `bgSurfaceElevated` bubbles, Accept button `success`, Discard button neutral `textSecondary` outline.
**States:** Loading (AI response bubble shows animated typing-dots while awaiting backend), Error (failed refine call → inline error bubble + "Try Again" text link), Empty (first open with no history shows a friendly prompt: "Tell me what to change — e.g. 'make it punchier'").

---

### Screen 10 — Projects History & Archive Screen
**Purpose:** Browse, search, and manage all past projects

**Features:** Search bar, date-range filter, project list (thumbnail + title + date + status badge), swipe-to-delete, pagination (infinite scroll, 20/page)

**Layout:** App bar with search field, filter icon button, `ListView.builder` of project cards below, bottom nav.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Search field (app bar) | Rounded text field, `bgSurface` | `search` (leading) | Filters list by title (FR-62) |
| 2 | Filter icon (app bar) | Icon button | `sliders` | Opens date-range filter bottom sheet |
| 3 | Project card (tap) | Card, thumbnail + title + date + status chip | — | Navigate → Project Detail Screen |
| 4 | Project card (swipe-left) | Reveals red delete action | `trash` | Confirms then deletes project (FR-63, cascades per `db.md`) |
| 5 | Status badge (on card) | Small pill: `success`/`warning`/`error` tinted | — | Non-interactive; shows completed/processing/failed |
| 6 | Bottom nav: Home / History / Settings | Bottom nav bar | `home`/`folder`/`settings` | Switches root tab |

**Colors:** `bgPrimary` background, status badges: Completed = `success`, Processing = `warning` (pulsing), Failed = `error`.
**States:** Loading (5 shimmer cards), Empty (illustration + "No projects yet" + "Start Recording" CTA → Studio Home), Error (failed to fetch list → full-screen error + Retry).

---

### Screen 11 — Project Detail Screen
**Purpose:** Lightweight wrapper that loads a saved project's assets before handing off to the Content Dashboard

**Features:** Loads `generated_assets` for the selected `project_id`, then pushes Content Dashboard (or shows Retry if the project's status is `failed`)

**Layout:** Transient — shows a centered loading spinner while fetching, then immediately navigates; if status is `failed`, shows a static error state with a "Regenerate" CTA instead of navigating.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Regenerate" (only if project status = failed) | Filled pill, `accentPrimary` | `refresh_cw` | Re-submits generation using the stored `video_url` |
| 2 | Back (app bar) | Icon button | `arrow_left` | Navigate back → History |

**Colors:** `bgPrimary` background, `error`-tinted icon for failed state.
**States:** Loading (spinner), Error (failed project → static error state as above), otherwise auto-navigates to Screen 7.

---

### Screen 12 — Settings Screen
**Purpose:** Theme, default tone, and account actions

**Features:** Theme toggle (Dark/Light), default tone selector, notification preferences toggle, sign out, app version footer

**Layout:** Grouped list sections ("Appearance", "Generation Defaults", "Notifications", "Account"), each row a `ListTile` with trailing control (switch/chevron).

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Dark Mode" toggle | `ListTile` + `Switch`, active track `accentPrimary` | `moon` | Toggles theme, persists locally (FR-80) |
| 2 | "Default Tone" row | `ListTile` + trailing chevron, shows current value | `sliders` | Opens tone picker bottom sheet (Developer/Casual/Executive) (FR-81) |
| 3 | "Push Notifications" toggle | `ListTile` + `Switch` | `bell` | Toggles FCM opt-in/out |
| 4 | "Account" row | `ListTile` + chevron | `user` | Navigate → Profile / Account Screen |
| 5 | "Sign Out" | `ListTile`, `error`-tinted text | `log_out` | Confirms then signs out → navigate → Auth Screen (FR-14) |
| 6 | Bottom nav: Home / History / Settings | Bottom nav bar | `home`/`folder`/`settings` | Switches root tab |

**Colors:** `bgPrimary` background, section headers `textSecondary` uppercase caption style, destructive row (Sign Out) in `error`.
**States:** No loading/empty; Error only on toggle-save failure (inline snackbar).

---

### Screen 13 — Profile / Account Screen
**Purpose:** View/edit basic account info

**Features:** Avatar, editable full name, read-only email, member-since date, delete-account link

**Layout:** Centered avatar with edit-overlay icon, form fields below, "Save Changes" primary button, destructive "Delete Account" text link at bottom.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Avatar edit overlay | Circular icon button over avatar | `camera` | Opens `image_picker` to update avatar |
| 2 | "Save Changes" | Filled pill, `accentPrimary`, full-width | — | Updates `profiles.full_name`/`avatar_url` |
| 3 | "Delete Account" | Text link, `error` | — | Confirmation dialog → cascades delete per `db.md`, signs out |

**Colors:** `bgPrimary` background, form fields `bgSurface`.
**States:** Loading (Save button inline spinner), Error (inline field errors or toast on failure).

---

### Screen 14 — Notification Center Screen
**Purpose:** In-app history of past push notifications

**Features:** List of past notifications (title, body, timestamp, read/unread dot), tap to deep link into the related project

**Layout:** Simple `ListView.builder`, unread items have a `accentPrimary` dot + bolded title.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Notification row (tap) | List item, unread = bold + dot | `bell` (leading, unread only) | Marks read, navigate → Content Dashboard for that `project_id` (FR-71) |
| 2 | "Clear All" (app bar) | Text button, `textSecondary` | `trash` | Clears `notifications_log` for this user (soft — marks all read, or hard delete per confirmation) |

**Colors:** `bgPrimary` background, unread dot `accentPrimary`.
**States:** Loading (shimmer rows), Empty (illustration + "You're all caught up"), Error (retry state).

---

### Screen 15 — Error / No-Internet Screen
**Purpose:** Full-screen overlay when connectivity is lost mid-session

**Features:** Illustration, message, auto-retry on connectivity restoration, manual retry button

**Layout:** Centered illustration (unplugged cable / offline motif), H2 message "You're offline", Body sub-text, Retry button.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Retry" | Filled pill, `accentPrimary` | `refresh_cw` | Re-checks `connectivity_plus` status; auto-dismisses overlay on success |

**Colors:** `bgPrimary` background, illustration in muted `textSecondary` duotone (deliberately less vibrant than active states).
**States:** This screen IS the "no connection" state; auto-dismisses when connectivity returns (NFR-11).

---

## ADMIN PANEL SCREENS (Flutter Web)

---

### Screen 16 — Admin Login Screen
**Purpose:** Restricted email/password login for `is_admin` users only

**Features:** Email + password fields only (no Google Sign-In for admin, per SRS FR-90 gating design), access-denied messaging for non-admin accounts

**Layout:** Centered card (max-width 420px) on `bgPrimary` full-bleed web background, logo top, form fields, primary CTA.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | "Log In" | Filled pill, `accentGradient`, full-width of card | — | Authenticates via Supabase, checks `is_admin`; success → Admin Dashboard, failure → inline "Access denied" error |

**Colors:** `bgPrimary` background, card `bgSurface` with `border` outline.
**States:** Loading (button spinner), Error ("Invalid credentials" or "This account does not have admin access").

---

### Screen 17 — Admin Dashboard
**Purpose:** Top-level KPI overview

**Features:** 3 KPI cards (Total Users, Generations Today, 24h Error Rate), side navigation to Users/Logs

**Layout:** Left sidebar nav (Dashboard/Users/Generation Logs/Error Logs/Sign Out), main content area with 3 KPI cards in a row, simple bar chart of generations over last 7 days below.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Sidebar: "Dashboard" | Nav item, active = `accentPrimary` left-border + tinted background | `layout_dashboard` | Current screen |
| 2 | Sidebar: "Users" | Nav item | `users` | Navigate → Admin Users Table Screen |
| 3 | Sidebar: "Generation Logs" | Nav item | `activity` | Navigate → Admin Generation Logs Screen |
| 4 | Sidebar: "Error Logs" | Nav item | `alert_triangle` | Navigate → Admin Error Logs Screen |
| 5 | Sidebar: "Sign Out" | Nav item, bottom of sidebar, `error`-tinted text | `log_out` | Signs out → Admin Login Screen |
| 6 | KPI card (each, non-interactive) | Card, large number + label | — | Displays `admin_daily_stats` view values (FR-91) |

**Colors:** `bgPrimary` main area, `bgSurface` sidebar with `border` right-edge divider, KPI card numbers in `accentPrimary`/`accentSecondary`/`error` (error rate card only turns `error`-tinted if > 5%).
**States:** Loading (KPI cards shimmer), Error (failed stats fetch → inline retry banner).

---

### Screen 18 — Admin Users Table Screen
**Purpose:** Browse/search all registered users

**Features:** Searchable, paginated table (email, signup date, project count), row click for detail

**Layout:** Same sidebar shell as Screen 17, top search field + page-size selector, data table below.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Search field | Rounded input, `bgSurface` | `search` | Filters table by email (FR-92) |
| 2 | Table row (click) | Row hover = `bgSurfaceElevated` | — | Expands a detail drawer (project count, join date, last active) |
| 3 | Pagination controls (bottom) | Icon buttons | `chevron_left`/`chevron_right` | Pages through the user list |

**Colors:** `bgPrimary` main area, table header row `bgSurfaceElevated` with `textSecondary` uppercase labels.
**States:** Loading (table skeleton rows), Empty (no users match search), Error (retry banner).

---

### Screen 19 — Admin Generation Logs Screen
**Purpose:** Monitor generation request volume, latency, and status

**Features:** Table of last 200 requests (timestamp, user email, status, latency), status filter chips

**Layout:** Same sidebar shell, filter chip row (All/Success/Failed) above table.

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Filter chip ("All"/"Success"/"Failed") | Chip group, selected = `accentPrimary` fill | — | Filters the logs table (FR-93) |
| 2 | Table row (click) | Row hover state | — | Expands raw request/response detail drawer |

**Colors:** Status column: Success = `success` pill, Failed = `error` pill, Processing = `warning` pill.
**States:** Loading (skeleton), Empty ("No generations match this filter"), Error (retry banner).

---

### Screen 20 — Admin Error Logs Screen
**Purpose:** Surface backend exceptions for triage

**Features:** Chronological error list (timestamp, endpoint, error message, stack trace expandable), severity filter

**Layout:** Same sidebar shell, list of expandable error cards (collapsed = one-line summary, expanded = full trace in `Code` typography).

| # | Button Label | Visual Style | Icon | Action / Navigation Target |
|---|---|---|---|---|
| 1 | Error card (click to expand) | Card, `error`-tinted left-border | `chevron_down`/`chevron_up` | Expands/collapses stack trace |
| 2 | "Copy Trace" (inside expanded card) | Small icon button | `copy` | Copies stack trace to clipboard for debugging |

**Colors:** `bgPrimary` main area, error cards `bgSurface` with `error`-tinted left-border, expanded trace text in `Code` style on `bgSurfaceElevated`.
**States:** Loading (skeleton), Empty ("No errors in this period 🎉" — positively framed), Error (meta-error: retry banner if the logs endpoint itself fails).

---

## Bottom Navigation Summary (mobile app root shell)
| Tab | Icon (inactive/active) | Screens reached |
|---|---|---|
| Home | `home` outline / `home` filled, `accentPrimary` | Screen 4 |
| History | `folder` outline / filled | Screen 10 |
| Settings | `settings` outline / filled | Screen 12 |

Admin panel uses a persistent left sidebar (Screens 17–20) instead of bottom nav, per standard web-admin convention.
