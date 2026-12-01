# AGENTS.md

## Layout / entrypoints

- Two independent deliverables, no root package manager: Flutter app in `app/` (`app/lib/main.dart`, feature-first `core/` + `features/`), Go API in `server/` (`server/cmd/api/main.go`, module `server`, Echo + pgx + sqlc).
- Generated code is committed, never hand-edited: Dart `*.g.dart` / `*.freezed.dart`, Go `server/internal/platform/db/generated` (sqlc), `server/docs` (swag). Regenerate with the commands below.
- `docs/**` is intent/draft, not always live behavior: Requirements describes unreleased features; Auth Domain Architecture has stale paths/framework names; HTTP Response Contract's "not implemented" status is stale. Trust `app/lib` and `server/internal`.

## Commands / verification

- Flutter, from `app/`: `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter build apk --debug`. CI has no `flutter test` job and no tracked widget tests.
- Go, from `server/`: run `make tools` once; after SQL/annotation edits run `make generate` (`sqlc generate` + `swag init`). Full local pipeline: `make ci`; `make build` also runs staticcheck + tests. The root `Makefile` is a thin wrapper and skips codegen/staticcheck.
- CI also enforces `go mod tidy` cleanliness, `go vet ./...`, `go build ./...`, `go test ./... -race -cover`; Flutter CI fails if regenerated Dart files differ from the commit.
- Focused Go test: `cd server && go test ./internal/auth/service -run '^TestSignupService$'`; add `-v` as needed. Staticcheck uses `checks = ["all"]`, so exported Go symbols need proper doc comments.
- `server/.env` holds live credentials: untracked, never commit or echo. Run the server from `server/` so `config.Load`'s `godotenv.Load()` finds it.
- `make migrate-up` expects `DATABASE_URL` already exported: `set -a; source .env; set +a`. Don't use `export $(grep ...)`; quoted/spaced values break.
- `deploy-dev.yml` is manual and develop-only, always checks out `develop`, runs goose migrations before deploying, then force-pushes into a shared Hugging Face Space. Don't trigger casually. CI uses path filters (`app/**`, `server/**`); root-only doc changes run neither job.

## Working rules / gotchas

- Commit only on explicit instruction ("commit"). Check `git status` first and exclude the user's WIP; use conventional messages like `feat(server): ...`, `chore(swag): ...`.
- `TODO.md` sections are logical commits. When a section is finished, stop and remind the user to commit it (with the section's suggested message) before starting the next one.
- Default split: user owns screens/controllers; agent owns server + data layer (models/remote/repository) unless explicitly handed UI. The user runs no DB commands; agent owns migrations and verification. Keep replies short and direct.
- Read `TODO.md` and `HANDOFF.md` before UI/scope work; they track active branch/PR plans and the deliberately minimal MVP (no roles, orgs, billing, invitations, milestones). Don't expand scope from `docs/**`.
- Server layering is handler → service → repository → sqlc; project authorization lives in services, not handlers. New error codes must be mirrored in server `httperr.Classify` and Flutter `AppErrorView` in the same change.
- `apiresponse.Reject` returns `nil` after writing an envelope; write-and-stop paths need a sentinel so handlers don't continue and double-write.
- Rate limiting depends on `TRUSTED_PROXY_CIDRS`: leaving it empty behind a proxy puts all users in one 429 bucket.
- `ApiConstants.baseUrl` switches on `kDebugMode`: debug hits `localhost:8080` (Android emulator: `10.0.2.2`), release hits the hosted `/studio/` backend.
- Flutter convention: no SharedPreferences for server-owned truth; no `initState` / `useEffect` fetching — the first provider watch fetches.

## Flutter UI / Anti-over-engineering rules

- **Reference standard**: `app/lib/features/auth` is the gold standard for UI and controllers. Keep widget trees flat, idiomatic, and minimal.
- **Offline Shadcn documentation**: The official docs site can be down. Full offline documentation and component examples are vendored locally in `docs/shadcn_ui/` (`docs/shadcn_ui/SKILL.md`, `docs/shadcn_ui/components/*.md`, `docs/shadcn_ui/guides/*.md`). Always check these before implementing UI.
- **Native Flutter & Shadcn first**: Never build bespoke micro-frameworks or custom layout pipelines. Do not roll custom sliding overlay managers using `TweenAnimationBuilder`, `Transform.translate`, `BackdropFilter`, and manual key listeners when Flutter or `shadcn_ui` primitives already exist.
- **Banned hover anti-pattern**: NEVER write a `StatefulWidget` + `MouseRegion` + `setState` + `_hovered` bool just to change colors on hover. Use native `InkWell(hoverColor: ...)`, `ShadButton`, or theme hover states.
- **No prop-drilling pipes**: Avoid monolithic widget constructors with >5 arguments (e.g. passing 15 props into headers). Let child widgets read theme, session, or query state via Riverpod/hooks where consumed.
- **No inline business logic in UI**: Keep `build()` and render helpers pure presentation. Sorting, status filtering, and query matching belong in Riverpod controllers/providers, not inline inside `_body()` or UI methods.
- **No layout entrapment in leaf widgets**: Leaf presentation widgets (like empty states or badges) must never hardcode heavy outer padding (e.g. `UIConstants.xxl`) or forced `Center` that fights parent layout alignment and triggers viewport overflows.

### Shadcn UI Component Mapping Cheat Sheet

| UI Need | What to Use (`package:shadcn_ui`) | Local Guide / Docs | Banned Anti-Pattern |
| :--- | :--- | :--- | :--- |
| **Side sheet / Right drawer** | `showShadSheet(side: ShadSheetSide.right)` | `docs/shadcn_ui/components/sheet.md` | ❌ `TweenAnimationBuilder` + `Transform.translate` + `BackdropFilter` |
| **Modal / Dialog** | `showShadDialog(...)` / `ShadDialog` | `docs/shadcn_ui/components/dialog.md` | ❌ Custom route barrier / gesture dismissers |
| **Dropdown / Popover** | `ShadPopover` / `ShadContextMenu` | `docs/shadcn_ui/components/popover.md` | ❌ Custom `OverlayEntry` management |
| **Tabs / Toggle Segment** | `ShadTabs` / `ShadToggleGroup.single` | `docs/shadcn_ui/components/tabs.md` | ❌ Custom `Row` of `AnimatedContainer` with manual state |
| **Status / Filter Chips** | `ShadBadge` / `ShadButton.outline` | `docs/shadcn_ui/components/badge.md` | ❌ Custom chip widgets with `GestureDetector` |
| **Card / Surface** | `ShadCard` | `docs/shadcn_ui/components/card.md` | ❌ `Container` + `MouseRegion` + `_hovered` bool |
| **Form Inputs & Validation** | `ShadForm` + `ShadInputFormField` | `docs/shadcn_ui/components/form.md` | ❌ Bespoke `TextEditingController` validation loops |
| **Multi-line Text** | `ShadTextarea` | `docs/shadcn_ui/components/textarea.md` | ❌ Unbounded raw `TextField(maxLines: null)` |
| **Dividers & Separators** | `ShadSeparator` | `docs/shadcn_ui/components/separator.md` | ❌ Manual `Divider` or 1px colored containers |
| **Toasts / Alerts** | `ShadToaster` / `ShadAlert` | `docs/shadcn_ui/components/alert.md` | ❌ Custom overlay snackbar wrappers |
| **Icons** | `LucideIcons` (from `shadcn_ui`) | — | ❌ Mixing Material `Icons` |
