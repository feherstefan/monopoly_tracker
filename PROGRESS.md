# PROGRESS

Live checkpoint for the launch push. If a session stops, resume from **Next steps**.

Branch: `rebuild/v2-architecture` (pushed to `origin`). Product name: **Carnet** (the old working title used a trademark; see `store-launch/` for naming).

## Decisions (from the owner, 2026-12-07)
- Rename away from the "Monopoly" trademark → **Carnet** ("Carnet: Board Game Banker" / "Carnet: Bancherul de joc").
- Voiceover via the ElevenLabs connector; `promo-video/scripts/generate-voiceover.ts` is the reproducible API pipeline.
- Install Android toolchain (JDK + cmdline-tools via Homebrew) and build a release AAB/APK. iOS release build waits for Xcode (owner installs it).
- npm installs allowed; push the branch to GitHub (no merge to main); LAN multiplayer in scope; owner's email is the support/privacy contact.
- Single shared device stays the default; LAN multiplayer is an option on top.

## Done
- [x] Repo cloned to ~/Documents/monopoly_tracker, branch `rebuild/v2-architecture`
- [x] PRODUCT.md, visual direction chosen (CEC Passbook), surface brief `.impeccable/surfaces/lib-ui.md`
- [x] Platform folders regenerated for Flutter 3.50; board data cleaned to `assets/boards/classic.json`
- [x] Domain models + pure engine (Vanilla) + Romanian Mode rule layer
- [x] Riverpod state, undo stack, persistence, EN/RO localisation
- [x] UI: setup, table, deeds, trade, passbook, all sheets and Romanian prompts
- [x] 48 tests passing (engine math + widget flows)
- [x] Finish review: 8 material fixes resolved; leftover contrast/typeface/spacing fixes applied

## Active sub-agents (2026-12-07 night)
- promo-video/ (Remotion + ElevenLabs connector voiceover)
- store-launch/ (metadata, screenshots, icon, legal, compliance)
- marketing/ (landing page, social, press)
- DESIGN.md (impeccable documenter)
- lib/ + test/: LAN multiplayer (serializable GameCommand, host/client backends, Bonjour + manual join) and test expansion
Main session: Android toolchain + release build, icon wiring, integration.

## Status
- [x] Rename to Carnet across app, platforms, docs (c4c99f7)
- [x] Android toolchain + signed release AAB (`build/app/outputs/bundle/release/app-release.aab`, signed CN=Stefan Feher)
- [x] DESIGN.md (f7bc8fb)
- [x] LAN multiplayer: GameCommand protocol, Host/Client backends, Bonjour + manual join, per-phone privacy (1aea14b)
- [x] Tests: 170 passing (engine math, guardrails, commands, LAN integration, widget flows, street names)
- [x] Original street names by default; classic names opt-in (f199433) — removes the board's trade dress from screenshots/store
- [x] `marketing/` kit (46dadc6)
- [ ] `store-launch/` kit + app icon (sub-agent running)
- [ ] `promo-video/` Remotion project + voiceover (sub-agent running)
- [ ] Wire app icon into Android/iOS/web, rebuild AAB, final verification

## Checkpoint 2026-12-08 (after a usage-limit pause)
- All four agents (multiplayer+tests, promo, marketing, store-launch) were stopped by the 5-hour limit and have been resumed from their saved state.
- Android: OpenJDK 17 (Homebrew formula; the Temurin cask needs an admin password), SDK 36 + build-tools, licenses accepted, `flutter doctor` Android ✓.
  Release signing: upload key at ~/.carnet-keys/carnet-upload.jks, passwords in android/key.properties (gitignored). BACK BOTH UP. build.gradle.kts falls back to debug signing without key.properties.
  First `flutter build appbundle` failed while multiplayer edits were mid-flight; rebuild after that agent finishes.
- DESIGN.md committed (f7bc8fb). Stamp words stay Romanian in both languages on purpose (CEC passbook material).

## Blockers
- iOS release build: Xcode is not installed (only Command Line Tools). Owner must install Xcode from the App Store, then run `flutter build ipa`.
- Store submission and real signing keys are the owner's to do.

## Next steps
1. When store-launch finishes: review, wire icon PNGs into android/ios/web, rebuild AAB, commit.
2. When promo-video finishes: review renders/stills, commit (mp4s stay ignored), push.
3. Final: flutter analyze + test + build web + appbundle; update this file to 100%.

## Commands
```bash
flutter pub get && flutter gen-l10n
flutter analyze && flutter test
flutter build web
flutter build appbundle --release      # Android (needs SDK)
flutter build ipa --release            # iOS (needs Xcode)
```
