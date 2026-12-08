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

## In progress
- [x] Rename to Carnet across app, platforms, docs (commit c4c99f7)
- [ ] Android toolchain install + release build
- [ ] DESIGN.md (impeccable documenter)
- [ ] LAN multiplayer (serializable commands, host/join over WebSocket, QR join)
- [ ] Test expansion (commands, multiplayer, more flows)
- [ ] `promo-video/` Remotion project (sub-agent)
- [ ] `store-launch/` kit + app icon (sub-agent)
- [ ] `marketing/` kit (sub-agent)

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
1. Rename app → commit.
2. Android toolchain → `flutter build appbundle` → commit.
3. Multiplayer → tests → commit.
4. Integrate sub-agent deliverables → final verify → push.

## Commands
```bash
flutter pub get && flutter gen-l10n
flutter analyze && flutter test
flutter build web
flutter build appbundle --release      # Android (needs SDK)
flutter build ipa --release            # iOS (needs Xcode)
```
