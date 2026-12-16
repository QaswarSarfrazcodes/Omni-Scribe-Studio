# stitch.md — OmniScribe Studio
### Ready-to-paste Prompt for Google Stitch (or Figma AI) — Full App Mockup Generation

Paste the block below into Stitch as your project brief. It's split into a **Global Design Brief** (paste once, first) and **Per-Screen Prompts** (paste one at a time, in order, referencing the Global brief so Stitch keeps visual consistency across screens).

---

## GLOBAL DESIGN BRIEF (paste first, before any screen)

```
App: OmniScribe Studio — a mobile AI content studio that turns videos into blogs,
LinkedIn posts, Twitter threads, and cover art.

Design direction: "Holographic OLED Dark" — futuristic, premium AI-tool aesthetic,
similar in spirit to Linear, Raycast, and Notion AI, but darker and more "generative AI"
coded with soft violet-to-teal glow accents.

Color palette:
- Background primary: #0B0F19 (near-black navy, true OLED dark)
- Surface / cards: #141926
- Elevated surface: #1C2233
- Primary accent: #7C5CFF (violet)
- Secondary accent: #00E0C6 (teal)
- Primary gradient: 135deg linear gradient from #7C5CFF to #00E0C6 — used on hero CTAs,
  the splash logo glow, and AI processing animations
- Text primary: #F5F6FA
- Text secondary: #9AA1B5
- Borders/dividers: #252B3D
- Error/destructive: #FF5C7A
- Warning: #FFB74D
- Success: #4ADE80

Typography: "Space Grotesk" for headings/display, "Inter" for body text, "JetBrains Mono"
for code blocks. Generous line height, confident large headline sizes (22-28sp) contrasted
with compact 12-15sp body/caption text.

Shape language: 16dp corner radius on cards, 12dp on buttons (28dp / fully pill-shaped on
primary CTAs), flat design with thin 1dp #252B3D borders instead of heavy drop shadows —
except primary CTA buttons and the AI processing orb, which get a soft glow shadow using
the accent gradient (blur ~24px, ~35% opacity).

Iconography: thin line-style icons (Lucide/Material Symbols Outlined family), 24dp default.

Spacing: 8dp base unit grid (4/8/16/24/32), 20dp horizontal screen padding.

Platform: Design for a mobile app (iOS + Android, 390x844 canvas) AND a responsive web
admin panel (1440x900 canvas, persistent left sidebar layout) sharing the same color/type
system.

Overall mood: confident, fast, "AI magic happening," premium developer-tool feel — NOT
playful/cartoonish, NOT corporate-SaaS-beige. Think "command center for content creation."
```

---

## PER-SCREEN PROMPTS (paste one at a time, referencing the Global Brief already established)

### 1. Splash Screen
```
Design the Splash Screen. Full-bleed #0B0F19 background. Centered app logo mark
(abstract geometric "O" shape suggesting a play button / recording ring) with a soft
pulsing glow behind it using the violet-to-teal gradient. App name "OmniScribe Studio"
in Space Grotesk Bold, 28sp, below the logo. No buttons, no text besides the app name —
pure brand moment. Bottom-safe-area is empty.
```

### 2. Onboarding Carousel (3 slides)
```
Design a 3-slide onboarding carousel. Each slide: top 60% shows an abstract illustration
(duotone violet/teal on dark background) representing: Slide 1 "Record once, publish
everywhere" (a phone recording icon fanning out into a blog/LinkedIn/Twitter icon trio),
Slide 2 "AI writes your blog, LinkedIn & Twitter in one pass" (a single glowing orb
splitting into 3 document icons), Slide 3 "Cover art generated automatically" (a photo
frame with sparkle icons). Bottom 40%: Space Grotesk headline + Inter sub-text, a dot page
indicator, "Skip" text link top-right, "Next" pill button bottom-right (violet fill,
white text, chevron-right icon), and on slide 3 replace "Next" with "Get Started" using
the full violet-to-teal gradient fill.
```

### 3. Auth Screen
```
Design the Auth Screen with a segmented control at the top toggling "Sign Up" / "Log In"
(active segment filled #7C5CFF, inactive transparent with #9AA1B5 text). Below: email
field, password field with an eye-icon visibility toggle, both as rounded #141926 filled
inputs with a thin #252B3D border and a #7C5CFF focus ring. A "Forgot password?" text
link in #00E0C6 right-aligned under the password field. Primary CTA button full-width,
pill-shaped, violet-to-teal gradient fill, label "Create Account" (or "Log In" depending
on segment). Below a divider line with "or" text, then an outlined "Continue with Google"
button (#141926 fill, #252B3D border, Google logo icon, white text). Footer text link
at the very bottom toggling between modes.
```

### 4. Studio Home Screen
```
Design the Studio Home Screen. Top app bar: circular avatar (left), "Hey, Qaswar 👋"
greeting text, notification bell icon (right, with a small violet unread-dot badge).
Below: 3 stacked large action cards, each #1C2233 elevated surface, 16dp radius, with an
icon + bold label + short sub-caption: "🔴 Record Video" (red accent dot + video-camera
icon, sub-caption "Capture directly from your camera"), "📁 Upload File" (upload-cloud
icon, sub-caption "Choose from your gallery"), "🔗 Paste URL" (link icon, sub-caption
"YouTube or TikTok link"). The Record card has a subtle #7C5CFF left-border accent stripe
to show it's the primary action. Below the cards, a "Recent Projects" section header
(Space Grotesk H2) followed by a horizontally scrolling row of project thumbnail cards
(16:9 thumbnail, title, relative date). Bottom navigation bar with 3 items: Home (active,
filled violet icon + label), History (folder icon), Settings (gear icon), all on a
#141926 bar with a top border.
```

### 5. Video Trimmer & Preview Modal
```
Design a bottom sheet modal (80% screen height, rounded top corners 24dp, #141926
background) over a dimmed scrim. Drag handle at top-center, close "X" icon top-right.
Video preview player fills the top third with a centered circular play/pause button
(violet fill, white icon) overlaid. Below: a horizontal trim scrubber bar showing video
thumbnail frames with two draggable teal (#00E0C6) trim handles at each end and a
duration label ("0:00 - 0:47"). Below that, a row of 3 tone selector chips: "Developer"
(selected, violet fill), "Casual", "Executive" (both unselected, outlined). Pinned to the
bottom: a full-width pill CTA "✨ Forge Content" with the violet-to-teal gradient fill and
a soft glow shadow.
```

### 6. AI Processing Screen
```
Design a full-screen AI Processing state. #0B0F19 background. Centered a large animated
glowing orb (concentric rings, violet-to-teal gradient, radar-pulse feel). Below the orb,
a vertical list of 5 stages, each with a leading icon/checkmark: "Uploading" (checkmark,
#4ADE80 success green, completed), "Analyzing" (checkmark, completed), "Writing" (a
spinning ring icon, currently active, #7C5CFF colored text), "Designing Cover" (a greyed
#9AA1B5 pending dot), "Done" (greyed pending dot). A "Cancel" text link centered at the
very bottom in #9AA1B5.
```

### 7. Content Dashboard (4 tabs)
```
Design the Content Dashboard. Top: a 16:9 cover art image banner with a dark gradient
overlay fading to transparent at the bottom for text legibility, a small "Regenerate"
icon chip (semi-transparent dark pill with a refresh icon) floating in the banner's
bottom-right corner. Below the banner: the project title in Space Grotesk H1. App bar
above the banner has a back-arrow (left) and a share icon (right), both simple icon
buttons on transparent background. Below the title: a horizontal tab bar with 4 tabs
"Blog" / "LinkedIn" / "Twitter" / "Chapters", active tab shown with a #7C5CFF underline
and bold text, inactive tabs in #9AA1B5. Blog tab content: rendered markdown with H2/H3
headings, bold text, and a dark syntax-highlighted code block styled in JetBrains Mono on
a #1C2233 background. A small "Copy" text+icon button top-right of the content area in
teal. A circular floating action button bottom-right, violet-to-teal gradient fill, with
a "wand-sparkles" icon and soft glow, labeled implicitly as the AI refine trigger.
```

### 8. Synchronized Video Player Screen
```
Design a screen with a fixed 16:9 video player pinned to the top (standard video control
bar with a violet-tinted progress scrubber), and below it a scrollable list of chapter/
transcript rows, each showing a small clock icon, a timestamp ("01:15"), and a title
("Key Demo"). The currently active chapter row has a #1C2233 background fill and a
#7C5CFF left-border accent stripe; inactive rows are transparent with #F5F6FA text.
```

### 9. Multi-Agent Refiner Chat (bottom sheet)
```
Design a chat-style bottom sheet (70% height, rounded top corners, #141926 background).
A row of 3 small target chips at the top ("Blog" selected in violet fill, "LinkedIn",
"Twitter" outlined). Below, a scrollable chat area: user messages as right-aligned
violet-tinted rounded bubbles, AI responses as left-aligned #1C2233 rounded bubbles, each
AI bubble followed by two small pill buttons "Accept" (green success fill) and "Discard"
(outlined neutral). At the very bottom, a rounded text input field with a placeholder
"Tell Claude what to change..." and a circular violet send button with an up-arrow icon.
```

### 10. Projects History & Archive Screen
```
Design a list screen with a search input at the top (rounded, #141926 fill, search icon
leading) and a filter icon button beside it. Below, a vertical list of project cards, each
showing a small square thumbnail, title, relative date, and a small status pill on the
right ("Completed" green, "Processing" amber pulsing dot, "Failed" red). Bottom navigation
bar matching Studio Home, with "History" tab active.
```

### 11. Settings Screen
```
Design a grouped settings list on #0B0F19 background. Section header "APPEARANCE" (small
caps, #9AA1B5) followed by a row "Dark Mode" with a trailing toggle switch (violet when
on). Section "GENERATION DEFAULTS" with a row "Default Tone" showing current value
"Developer" and a trailing chevron. Section "NOTIFICATIONS" with a "Push Notifications"
toggle row. Section "ACCOUNT" with an "Account" row (chevron) and a "Sign Out" row styled
in red/error text with a log-out icon. Bottom navigation matching other screens, Settings
tab active.
```

### 12. Admin Dashboard (Web)
```
Design a responsive web admin layout, 1440x900. Persistent left sidebar (280px wide,
#141926 background, right border) with nav items: Dashboard (active, violet left-border
accent + tinted background), Users, Generation Logs, Error Logs, and a Sign Out item
pinned to the bottom in red text. Main content area on #0B0F19: a row of 3 KPI cards
("Total Users" — large violet number, "Generations Today" — large teal number, "24h Error
Rate" — large number, green if low/red if elevated), followed by a simple 7-day bar chart
of generation volume below, styled with violet bars on a dark grid.
```

Repeat this same pattern (referencing the Global Design Brief) for the remaining screens
— Profile/Account, Notification Center, No-Internet, Admin Login, Admin Users Table, Admin
Generation Logs, Admin Error Logs, Project Detail — using the full button/icon/color
specification already defined per-screen in `screens.md` §Screens 11, 13–20 as the source
of truth for each prompt's content.
```
