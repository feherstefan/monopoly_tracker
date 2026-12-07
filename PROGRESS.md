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

## In progress
- [ ] Rename to Carnet across app, platforms, docs
- [ ] Android toolchain install + release build
- [ ] DESIGN.md (impeccable documenter)
- [ ] LAN multiplayer (serializable commands, host/join over WebSocket, QR join)
- [ ] Test expansion (commands, multiplayer, more flows)
- [ ] `promo-video/` Remotion project (sub-agent)
- [ ] `store-launch/` kit + app icon (sub-agent)
- [ ] `marketing/` kit (sub-agent)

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
