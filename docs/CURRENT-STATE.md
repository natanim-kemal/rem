# rem — Current State

> Authoritative snapshot of what is actually implemented, verified against the code on 2026-11-20.
> The numbered docs and `implementation_plan.md` are the **original design/roadmap**. Where they
> disagree with this file, this file wins. Items in those docs that are not listed here as shipped
> are **future plans**, not existing behaviour.

---

## 1. What rem is

An offline-first "read it now" vault: save links, images, videos, books and notes from any Android
app (share sheet) or the Chrome extension, get smart reminders, browse/search locally, and ask an AI
chat grounded in the saved content.

**Shipping platforms:** Android (Flutter) and a Chrome MV3 extension. There is no iOS or web build
in this repository. The roadmap's iOS/web targets, social features, monetization and voice input are
not implemented.

## 2. Stack (actual)

| Layer | Technology |
|-------|------------|
| Mobile | Flutter/Dart 3.14, version `1.4.0+1`, Android only |
| Local DB | Drift 2.28 + `sqlite3_flutter_libs 0.6.0+eol` (source of truth, FTS5 search) |
| State | Riverpod 3 — classic `NotifierProvider`/`StreamProvider`/`FutureProvider`, **not** `@riverpod` codegen |
| Navigation | `PageView` + `PageController` custom bottom bar in `shell_screen.dart`; `go_router` is a declared but unused dependency |
| Backend | Convex (TypeScript), called over plain HTTP `POST /api/{query,mutation,action}` — no realtime/WebSocket client |
| Auth | Clerk via `clerk_flutter` (beta); a `"convex"` JWT template feeds the Convex client and the extension pairing flow |
| Push | Firebase Cloud Messaging + `flutter_local_notifications`, `workmanager`, `timezone` |
| AI | Streaming multi-provider chat (8 free models across Groq, OpenRouter, Mistral, SambaNova) via `/chat/stream` — **not** Gemini |
| HTTP | `dio` (app), `http` (tests), Convex `fetch` actions |
| Other | `flutter_animate`, `cached_network_image`, `google_fonts` (DM Sans), `webview_flutter`, `ota_update`, `flutter_markdown`, `metadata_fetch`, `receive_sharing_intent`, `image_picker` |

Models are **Drift table classes** (`Item`, `User`, `Tag`) plus a small `content_block.dart`.
`freezed`/`json_serializable` are dependencies but barely used. There is no `domain/` layer,
no `app.dart`, and no `l10n/`.

## 3. Repository layout

```
apps/mobile/lib/
  main.dart                 entry: dotenv -> Firebase -> ProviderScope -> ClerkAuth -> MaterialApp
  core/                     config, services (convex_client, chat_service, chat_stream_client,
                            notification_service, metadata_service, share_service, update_service)
  data/                     database/database.dart (Drift tables + FTS + sync tables),
                            models, repositories, services, sync/sync_engine.dart
  models/                   content_block.dart
  presentation/             screens (12), widgets (9), theme/app_theme.dart, providers/
  providers/                auth, data, chat, notification, theme providers
convex/
  schema.ts                 10 tables
  items.ts users.ts notifications.ts pairing.ts crons.ts http.ts chat.ts auth.config.ts
  chat/                     extract, gateway, search, models, internal (+ 2 vitest files)
extension/                  Chrome MV3: background.js, content.js, popup.html, manifest.json
docs/                       this file + the original plan/design docs
scripts/                    lefthook pre-commit + commit-msg validators
```

## 4. Convex schema (actual, 10 tables)

`users` (notification prefs, `isPremium`, `defaultModel`), `items` (priority/status/tags,
`visibility`, `isFavorite`, `syncStatus`, `localId`, reminder/snooze fields), `tags`,
`notificationLog`, `userStats`, `pushTokens` (platform `android`|`web`, no iOS), `sharedStashes`,
`pairingCodes` (8-character device linking), `chatContent` (URL text cache), `chatStreams`.

## 5. Shipped features

- **Capture:** Android share intent, URL metadata fetch, image picker, duplicate detection, manual add.
- **Organize:** rich previews, type/status/priority filters, local FTS5 search (online/offline), tags.
- **Manage:** swipe-to-read / swipe-to-archive with undo, delete with confirmation, edit priority/tags.
- **Reminders:** FCM + local notifications, 30-minute Convex cron, priority cadence (3/2/1 per day)
  with cooldowns, quiet hours, daily cap, digest fallback, snooze, notification actions and history.
- **Stats:** 24h/7d/30d/365d ranges, read time, completion rate, weekly saved-vs-read chart, streaks.
- **AI chat:** streamed answers over 8 free models, content extraction, optional web search, content
  caching, stream accounting; chat sessions and message history stored locally.
- **Offline-first:** Drift is source of truth; `SyncEngine` pushes `SyncQueue` changes and pulls via
  `getItemsSince`, last-write-wins conflict resolution, connectivity listener, sync status widget.
- **Extension:** MV3, one-click save (popup/context menu/shortcut), priority picker, success toast,
  pairing-code auth; Convex HTTP routes `POST /items`, `GET /users/me`, `POST /chat/stream`.
- **Account:** Clerk sign-in, JSON export, account deletion, privacy policy / terms screens.

## 6. Current status and known gaps

| Area | Status |
|------|--------|
| Phases 1–3 (foundation, MVP CRUD, offline-first) | Complete |
| Core UI + chat + stats + webview + extension | Implemented |
| AI auto-categorization / auto-tags | **Not implemented** (read-time estimate only) |
| Monetization, social stashes, voice input | **Not implemented** (schema fields exist for `isPremium`/`sharedStashes`) |
| `PendingNotifications` table | Exists but delivery logic is not wired |
| Tests | Chat coverage only: `test/chat/*` (5 Dart files) + `convex/chat/*.test.ts` (2 files) + one `widget_test.dart` smoke test. No sync/notification/auth/screen tests. 70% coverage target unmet. |
| `sqlite3_flutter_libs: 0.6.0+eol` | End-of-life pin — maintenance risk |
| `clerk_flutter: ^0.0.14-beta` | Beta dependency |

## 7. CI/CD (actual)

- `.github/workflows/ci.yml` — Flutter format/analyze/test/coverage, Convex codegen, extension
  manifest validation, Snyk SAST, OWASP ZAP DAST (gated by `PREVIEW_URL`) and a debug APK build.
  Android CI builds a **debug** APK with dummy config.
- `.github/workflows/deploy-convex.yml` — deploys Convex on pushes to `main` touching `convex/`.
- `.github/workflows/release-android.yml` — tagged (`v*`) / dispatch release: signed release APK +
  zipped extension published as a GitHub Release; Play Store upload is not wired.
- No iOS or web workflows, no Vercel deployment.

## 8. Design tokens (actual)

Light: background `#FFFFFF`, surface `#FAFAF9`, elevated `#F4F4F2`, text `#111111`/`#666666`/`#9A9A9A`,
divider transparent. Dark: background `#0B0B0B`, surface `#151515`, elevated `#1E1E1E`,
text `#F5F5F5`/`#9B9B9B`/`#6B6B6B`, divider transparent. Accent teal `#2FBF9A` (`#12836B` on light).
Typography: DM Sans via `google_fonts`. Nav bar has 4 tabs: Home, Chat, Stats, You.
