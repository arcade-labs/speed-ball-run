# CLAUDE.md — speed-ball-run

## What this is

SpeedBall Run is our accountability goal tracker. The hook: once you press play on a goal, you're locked in. No pause, no quitting, no unchecking a completion. The user creates a goal, optionally starts a timer, and the only way out is to finish it. Single-user app, per-user goals in Firestore, very small surface area.

## Lifecycle

- **Stage:** pre-launch but build-ready. App version `1.0.0+5`. Android closed testing was submitted with an earlier build; iOS App Store Connect record exists but submission was blocked on an Apple agreement sync issue.
- **Activity:** cold. Last commit was the `1.0.0+5` build bump in Feb 2026. No active feature work since. PLAN.md and PROGRESS.md both date to Feb 10-12, 2026.
- **Fragile areas to protect:** the four accountability invariants. (1) Timer never pauses once started. (2) Delete is only allowed when `accumulatedMs == 0` and the goal was never played. (3) Title edit is allowed anytime except after completion. (4) Completion is permanent. These are the product. Reverting any of them is a product change, not a fix.

## Stack

- **Language:** Dart 3.9+ (Flutter)
- **Framework:** Flutter
- **State:** `provider` (NOT Riverpod). `GoalProvider`, `AuthProvider`, `ThemeProvider` as `ChangeNotifier`s.
- **Routing:** `go_router` v17. Router instance is cached so settings changes do not replace the Navigator (see commit `4fbbda9`).
- **Backend:** Firebase
  - Project: `speed-ball-run` (dedicated, not shared with other apps)
  - Firestore DB: `(default)` is correct here because this project hosts only this app. Do NOT introduce a named DB without checking with Bibi first.
  - No Cloud Functions, no Storage. Just Firestore + Auth.
- **Auth:** Firebase Auth (Google Sign-In + Sign in with Apple)
- **iOS specifics:**
  - Bundle ID: `io.arcadelab.speedballrun` (LOCKED, App Store Connect record exists)
  - Deployment target: iOS 15.0
  - Display name: "SpeedBall Run"
  - Team: Luminary, LLC.
- **Android specifics:**
  - `applicationId`: `io.arcadelab.speedballrun`
  - Play Store SHA-1 is in Firebase (added to fix Google Sign-In `ApiException:10`)
- **Package manager:** `flutter pub`

## Repo layout

Flat Flutter project, NOT the `mobile/` convention used in our newer apps. All Flutter commands run from the repo root.

- `lib/` — app source (models, providers, services, screens, widgets, config)
- `test/` — unit + widget tests, with `golden/` and `helpers/` subfolders
- `ios/`, `android/`, `web/` — platform folders
- `assets/` — icons + launcher assets
- `firestore.rules`, `firebase.json` — Firebase config at repo root
- `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` — icon + splash config
- `GEMINI.md` — legacy doc from earlier scaffolding tool. Not maintained.
- `blueprint.md` — original scaffolding blueprint. Stale.

## Run / build / test

All commands run from the repo root (no `mobile/` subdir).

| What | Where | Command |
|---|---|---|
| Run on device | repo root | `flr` (zsh function: kills stale Xcode + Runner first) |
| Analyze | repo root | `flutter analyze` |
| Test | repo root | `flutter test` |
| Update goldens | repo root | `flutter test --update-goldens` |
| Build IPA | repo root | `flutter build ipa --release` |
| Build AAB | repo root | `flutter build appbundle --release` |

## Firebase boundaries — IMPORTANT

- The Firestore DB here is `(default)`, which is fine because the `speed-ball-run` Firebase project hosts only this app. This is the exception to the multi-DB rule, not a violation.
- Deploy command (humans only, from repo root):
  ```
  firebase deploy --only firestore:rules --project speed-ball-run
  ```
- **Autonomous agents: do NOT run `firebase deploy`.** When work touches `firestore.rules` or adds a new collection / subcollection, open a PR with a `## 🚨 Deploys needed` section in the description listing the exact command. The human runs it.
- Active Firestore paths: `users/{uid}/goals/{goalId}`. Owner-only read + write. Single rule block in `firestore.rules`. New subcollections need an explicit `match` block (rules do NOT cascade from parent).

## App-specific conventions

- **Four accountability invariants** (see Lifecycle above) are the product, not a phase. Tests in `test/goal_provider_*.dart` pin them. Never weaken them without an explicit product decision from Bibi.
- **Goal mutation goes through `GoalProvider`**, never directly to Firestore from a widget. The provider is the single writer.
- **`GoRouter` instance is cached** so theme / settings rebuilds do not blow away the Navigator stack. If you replace the router on every rebuild, you reopen the modal-sheet-dismissal bug fixed in commits `bac169d` and `4fbbda9`.
- **Theme switch must not freeze the app.** A stable `MediaQuery` wrapper is required so appearance settings can toggle without remounting the tree. Lesson from commit `8860be6`.

## Gotchas

- **No `.firebaserc` file.** Firebase project ID lives inline in `firebase.json` under `flutter.platforms.*.default.projectId`. The `--project speed-ball-run` flag is required on every deploy.
- **Flat layout, not `mobile/`.** Commands run from the repo root. Do not paste `cd mobile && ...` snippets from our other apps.
- **`README.md` is the default Flutter "myapp" template.** Ignore it. PLAN.md + PROGRESS.md are the real docs.
- **`GEMINI.md` and `blueprint.md` are stale.** They reflect the original scaffolding tools and do not match shipped behavior. Treat as historical context only.
- **PLAN.md and PROGRESS.md are 2.5+ months stale.** PROGRESS.md was last touched at `1.0.0+4`; the repo is now at `1.0.0+5`. Trust the git log and the code over the planning docs when they disagree.
- **Fresh worktrees do not carry gitignored Firebase configs.** Before running, copy `ios/Runner/GoogleService-Info.plist` and `android/app/google-services.json` from the main repo path (note: at repo root, not under `mobile/`).
- **Sheet background must follow the current theme**, not the theme that was active when the sheet opened. Wrap sheet content in a `ThemedSheet` (or equivalent) that reads `Theme.of(context)` live. Lesson from commit `7ff3db0`.

## Relevant skills

When working in this repo: `flutter-app`, `flutter-layout-gotchas`, `design`, `app-audit`, `testing`, `ship-apple` (for IPA + Transporter), `ship-android` (for AAB + Play Console).

## Read for current context

- `PLAN.md` — feature list (locked accountability invariants), App Store + Play Store checklists. Stale on dates, accurate on intent.
- `PROGRESS.md` — last session journal (Feb 10-12, 2026), blockers (App Store Connect agreement sync), next-session pointers.
- `firestore.rules` — single owner-scoped rule for `users/{uid}/goals/{goalId}`.
- `lib/providers/goal_provider.dart` — accountability invariants live here. Read before changing any goal mutation behavior.
- `git log --oneline -20` — most reliable source of what actually shipped, given how stale the planning docs are.
