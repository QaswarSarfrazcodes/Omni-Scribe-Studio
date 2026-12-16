# performance-tricks.md — OmniScribe Studio
### Coding Tricks to Keep the App Very Fast & Very Lightweight

---

## 1. App Size Reduction (target: ≤ 20MB per ABI)

- Build with ABI splitting + obfuscation:
```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=./symbols
flutter build appbundle --release --obfuscate --split-debug-info=./symbols   # for Play Store (preferred over raw APK)
```
- Use `flutter_svg` for all icons/illustrations instead of PNG/WebP where possible — vectors are a fraction of the size and scale without extra assets per density bucket.
- Load fonts via `google_fonts` with **on-demand caching**, not bundled `.ttf` files in `assets/` — avoids shipping font weights the user never sees.
- Run `flutter build apk --analyze-size` before every release to catch size regressions; keep a size budget log per release.
- Tree-shake icons: use `--tree-shake-icons` (default in release builds) so unused `IconData` from `Icons.*`/`MaterialIcons` isn't bundled.
- Avoid heavy packages with large native binaries unless essential — audit `video_compress` and `isar` native lib sizes per-ABI since both ship platform binaries.

## 2. Cold Start Speed (target: ≤ 2.5s on mid-range Android)

- Keep `main()` minimal — defer non-critical initialization (analytics, non-blocking Firebase setup) to *after* the first frame using `WidgetsBinding.instance.addPostFrameCallback`.
- Initialize `get_it` DI graph lazily (`registerLazySingleton`, not `registerSingleton`) so services are only constructed when first requested, not all at app boot.
- Use a native splash screen (`flutter_native_splash`) instead of a Flutter-rendered splash widget — the native splash paints instantly before the Dart VM/engine is even warm.
- Defer Supabase session restoration to run in parallel with the splash animation, not sequentially before it.

## 3. Single-Pass AI Generation (cost + speed)

- **Never** make 4 separate Gemini calls (blog, LinkedIn, Twitter, timestamps) — one structured JSON call per NFR-01 cuts both latency and free-tier quota usage by ~4x.
- Compress video client-side (`video_compress`, target ~720p/2-3Mbps) before upload — smaller payload uploads faster and Gemini processes it faster; also keeps you further under the free-tier per-request size ceiling.
- Cap recorded/uploaded video at 60 seconds server-side and client-side — this is the single biggest lever on both generation latency and staying inside daily quota.
- Kick off Pollinations image generation **in parallel** with rendering the text results on the Content Dashboard (don't block the whole screen waiting on the cover art) — show a shimmer placeholder in the cover art slot until it resolves.

## 4. Memory Management (avoid jank & leaks)

- Always `dispose()` `VideoPlayerController` and `ChewieController` in both the Trimmer modal and the Synchronized Video Player screen — leaking either is the #1 cause of memory bloat in video-heavy Flutter apps.
- Parse large AI JSON responses (especially the blog markdown + twitter array) inside a background isolate via `compute()` rather than on the UI thread, so a big response doesn't cause a visible frame drop.
- Use `cached_network_image` for every remote image (cover art, avatars) with a bounded memory cache size (`maxWidthDiskCache`/`memCacheWidth`) — never load a full-resolution Pollinations image into a 96dp thumbnail slot.
- Use `const` constructors everywhere possible in widget trees (enforced via `flutter_lints`' `prefer_const_constructors`) to avoid unnecessary rebuild allocations.

## 5. List & Scroll Performance

- Projects History list uses `ListView.builder` (never `ListView(children: [...])`) so only visible cards are built.
- Add `itemExtent` or `prototypeItem` to the History list where card height is fixed — lets Flutter skip layout measurement per item.
- Paginate the History query (Supabase `.range()`) at 20 items per page with infinite scroll, rather than fetching the user's entire project history at once.

## 6. Network Efficiency

- Use `dio`'s built-in caching interceptor for read-mostly admin dashboard KPI calls so repeated visits don't re-hit Supabase unnecessarily.
- Mask Render free-tier cold-start (~30-50s) with a dedicated "waking up the studio..." shimmer/animation state rather than a spinner — perceived performance matters as much as raw latency here.
- Retry failed generation requests with exponential backoff (max 2 retries) via a `dio` interceptor, rather than the BLoC re-triggering a fresh request every time the user taps retry.

## 7. Build/CI Speed (developer-facing, still "performance")

- Cache Flutter/Dart pub dependencies in GitHub Actions (`actions/cache` keyed on `pubspec.lock`) so CI test runs don't re-download packages every push.
- Run only affected test suites on PRs touching a single feature module where feasible (a full `flutter test` sweep still runs pre-merge to `main`).

## 8. Release Checklist (fast + light gate before every store submission)
- [ ] `flutter build apk --analyze-size` shows no unexpected size jump vs previous release
- [ ] Cold start measured on a real mid-range Android device (not just emulator) is ≤ 2.5s
- [ ] No `VideoPlayerController`/`ChewieController` leak warnings in DevTools memory profiler after a 5-project generation session
- [ ] `flutter analyze` and `dart fix --dry-run` both clean
- [ ] Golden tests for Content Dashboard tabs pass (catches accidental heavy-widget regressions)
