# PROGRESS

**Status: complete (2026-12-08).** Branch `rebuild/v2-architecture`, pushed to `origin`. Not merged to `main`.

Product: **Carnet**, "Carnet: Board Game Banker" (RO "Carnet: Bancherul de joc"). The app was renamed because the old working title used a trademark.

## Delivered
| Area | Where | State |
|---|---|---|
| App: Vanilla + Mod Românesc, EN/RO, CEC passbook UI | `lib/` | done; `flutter analyze` clean |
| LAN multiplayer: host/join over Wi-Fi, per-phone privacy | `lib/net`, `lib/state/backends.dart` | done |
| Tests | `test/`: 180 passing (engine math, guardrails, loans, ANAF roll distribution, bankruptcy, commands, LAN integration, widget flows) | done |
| Android release | `build/app/outputs/bundle/release/app-release.aab`, signed with the upload key | done |
| Design system | `DESIGN.md`, `.impeccable/design.json` | done |
| Promo video | `promo-video/`: 4 renders (EN/RO × 9:16/16:9, about 43 s) with ElevenLabs voice | done |
| Store kit | `store-launch/`: metadata, 28 screenshots, icon, feature graphic, legal, compliance, review notes | done |
| Marketing | `marketing/`: landing page, social pack, press pitch | done |
| App icon | wired into Android (adaptive + monochrome), iOS, macOS, web | done |
| Carnet Plus (one-time unlock of Mod Românesc; first game free; host-only for Wi-Fi play) | `lib/data/billing.dart`, `lib/state/plus.dart`, `lib/ui/sheets/plus_sheet.dart`; product setup in `store-launch/iap/README.md` | done; store products not created yet |

## Commands
```bash
# App
flutter pub get && flutter gen-l10n
flutter analyze && flutter test
flutter build web
flutter build appbundle --release      # needs JAVA_HOME=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home
flutter build ipa --release            # needs Xcode (not installed yet)

# Promo video
cd promo-video && npm install
npm run studio                         # preview
node scripts/render-all.mjs            # renders out/*.mp4
npm run voiceover                      # optional: regenerate voice via API (needs ELEVENLABS_API_KEY in .env, costs credits)

# Store kit length checks
python3 store-launch/metadata/validate_lengths.py
```

## Owner to-do (only you can do these)
1. **Back up the Android upload key:** `~/.carnet-keys/carnet-upload.jks`, with its passwords in `android/key.properties` (gitignored). Losing them locks you out of updates.
2. **iOS:** install Xcode, open `ios/Runner.xcworkspace`, set your Team, then run `flutter build ipa`. Not built or tested on a device yet.
3. **Developer accounts and upload:** Apple Developer and Google Play Console accounts, then upload. Follow the checklist in `store-launch/README.md`.
4. **Privacy policy URL:** host `store-launch/legal/privacy-policy.html` (e.g. GitHub Pages) and paste the URL into both stores.
5. **Decisions:**
   - The repo name `monopoly_tracker` contains the trademark. Rename it, or leave the store "marketing URL" empty.
   - The "Classic street names" setting (off by default) still ships the US names. Keep it for players who want names that match their board, or remove it before submitting.
6. **Carnet Plus:** accept Apple's Paid Apps agreement, set up a Play payments profile, create the `carnet_plus` product on both stores and test a sandbox purchase (`store-launch/iap/README.md`). Selling it most likely makes you an EU "trader", which puts a contact address on the store page; decide which address first.
7. **Watch the promo videos once** (`promo-video/out/*.mp4`); they were checked frame by frame, not played in real time.

## Not verified
- No physical device or emulator run: checks used the web build, widget tests and LAN tests on localhost. LAN play has not been tried across two real phones.
- Carnet Plus never ran against a real store: covered by unit/widget tests with a fake store and a web run with the demo store. The `in_app_purchase` calls need a sandbox purchase on a device.
- Store age ratings are expected values (Apple 13+, IARC PEGI 12 / Teen), not computed by the store tools.

## History
f1e9ab1 rebuild · c4c99f7 rename · f7bc8fb DESIGN.md · e1a6773 signing · 46dadc6 marketing · 1aea14b LAN + tests · f199433 original street names · 0f1cf56 store kit + icon · 89fe88e promo video · Carnet Plus
