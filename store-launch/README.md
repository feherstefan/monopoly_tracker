# Carnet store launch kit

Everything needed to submit **Carnet: Board Game Banker** / **Carnet: Bancherul de joc** (`com.feherstefan.carnet`) to the Apple App Store and Google Play, in English and Romanian. Nothing in this folder is committed; review it, then commit it yourself.

## Index

| Path | What it is |
|---|---|
| `metadata/app-store.en.md`, `app-store.ro.md` | App Store Connect fields: name, subtitle, promotional text, description, keywords, What's New, URLs, category (with reasoning), age rating, review contact |
| `metadata/google-play.en.md`, `google-play.ro.md` | Play Console listing: title, short and full description, release notes, category, tags, contact details, graphics to upload |
| `metadata/LENGTHS.md` | Character counts for every field against its limit (all pass). Regenerate with `python3 metadata/validate_lengths.py` |
| `screenshots/STORYBOARD.md` | Frame-by-frame plan (copy EN/RO, screen, layout spec) for iPhone 6.9", iPad 13", Android phone and Android tablets |
| `screenshots/ios-6.9/{en,ro}/01–05.png` | iPhone 6.9" screenshots, 1320 × 2868 |
| `screenshots/android-phone/{en,ro}/01–05.png` | Android phone screenshots, 1080 × 2160 |
| `screenshots/ipad-13/en/01.png` | iPad 13" screenshot, 2064 × 2752 |
| `screenshots/source/` | The unretouched app captures used (copies of `.impeccable/review/*.png`) |
| `screenshots/templates/` | `copy.json` (frame copy), `build_frames.py` (HTML per frame), `render.sh` + `cdp_shot.mjs` (headless Brave renderer), guilloché tiles |
| `icon/icon-1024.png` | App Store icon, opaque, square corners |
| `icon/play-store-512.png` | Google Play icon |
| `icon/android-foreground-432.png`, `android-background-432.png`, `android-monochrome-432.png` | Android adaptive icon layers (+ themed-icon layer) |
| `icon/ICON_SPEC.md`, `icon/src/` | Icon rationale, safe zones, how to wire it into the Flutter project; SVG sources and render script |
| `graphics/feature-graphic-1024x500.png`, `.ro.png` | Google Play feature graphic (EN and RO); source `graphics/src/feature-graphic.html` |
| `legal/privacy-policy.{md,html}`, `.ro.{md,html}` | Privacy policy (effective 8 December 2026); the HTML is self-contained and ready to host |
| `legal/terms-of-service.md`, `.ro.md` (+ `.html`) | Terms of use |
| `legal/build_html.py` | Rebuilds the HTML from the Markdown |
| `compliance/age-rating.md` | Apple age-rating answers, App Privacy, Google IARC, Data safety, other App content declarations, target-audience recommendation |
| `compliance/review-notes.md` | Notes for Apple and Google reviewers (how to test, Mod Românesc, LAN, trademark statement) |

## Things to decide or fix before submitting

1. **Repository URL contains a trademark.** The GitHub repo is named `monopoly_tracker`, and that URL is used as the optional Marketing URL (App Store) and Website (Play). Store reviewers and the publisher's brand team do search for the mark. Rename the repository (for example to `carnet`; GitHub redirects the old URL) and update the two URLs, or leave those optional fields empty.
2. **"Classic street names" setting.** The app now defaults to original street names and all screenshots show only those. The opt-in "Classic street names" setting still ships the US board's names. They are mostly real Atlantic City streets, but as a set they are strongly associated with the publisher. Consider removing it, or at least never showing or mentioning it in store material (this kit doesn't).
3. **Privacy manifest and export compliance (iOS).** Add `ios/Runner/PrivacyInfo.xcprivacy` (no tracking, no collected data, `NSPrivacyAccessedAPICategoryUserDefaults` reason `CA92.1`) and `ITSAppUsesNonExemptEncryption = NO` in `Info.plist`. Details in `compliance/age-rating.md`.
4. **Icon not wired in.** The new icon files are in `icon/`; the Flutter project still uses its old icons. See `icon/ICON_SPEC.md`.
5. **More screenshots.** Five phone frames plus one iPad frame are enough to submit (Apple needs ≥1, Play ≥2). Rent, trade, auction, Play together and house-rules frames are written up in `STORYBOARD.md` and need fresh captures with the original street names before they can be rendered.

## Submission checklist

### Both stores
- [ ] Decide items 1–2 above.
- [ ] Host `legal/privacy-policy.html` (and `privacy-policy.ro.html`, `terms-of-service*.html` alongside it) publicly, e.g. on GitHub Pages: create a repo or `gh-pages` branch, upload the files from `legal/`, enable Pages in the repo settings. Note the URL; the Support URL is the same page with `#support` appended.
- [ ] Check that the privacy policy's description of LAN mode still matches the build (Bonjour `_carnet._tcp`, address + 4-digit room code, unencrypted local traffic, host-only undo).
- [ ] Re-run `python3 metadata/validate_lengths.py` after any copy edit.

### Apple App Store
- [ ] Enrol in the Apple Developer Program (99 USD/year) as Stefan Feher (individual) or an organisation, then accept the agreements in App Store Connect. Carnet sells an in-app purchase, so also accept the **Paid Apps agreement** and fill in banking and tax forms (Business section); in-app purchases can't be submitted until they are active. EU distribution also needs the trader status declaration (DSA). Selling Carnet Plus most likely makes you a **trader**: Apple then shows an address, phone number and email on the EU product page. Decide what address to publish (some developers use a registered PFA address) before you declare. Google Play shows the same details for paid products under its own trader verification.
- [ ] In Certificates, Identifiers & Profiles register the App ID `com.feherstefan.carnet` (no special capabilities needed).
- [ ] In App Store Connect create the app: platform iOS, name "Carnet: Board Game Banker", primary language English (U.S.), bundle ID above, SKU `carnet-ios-001`.
- [ ] Items 3 and 4 above; set the version to 1.0.0 (build 1) in `pubspec.yaml` (already `1.0.0+1`).
- [ ] Build and upload: `flutter build ipa --release`, then upload `build/ios/ipa/*.ipa` with Transporter or Xcode Organizer (automatic signing with your team).
- [ ] App Information: categories Games (Board, Family) + Utilities; content rights "does not contain third-party content"; age rating questionnaire from `compliance/age-rating.md` (expected 13+).
- [ ] App Privacy: "Data Not Collected"; Privacy Policy URL = hosted page.
- [ ] Pricing and Availability: Free, all territories (or as you prefer).
- [ ] In-App Purchases > create **Carnet Plus** as in `iap/README.md` (non-consumable `carnet_plus`, price, EN/RO name and description, review screenshot `iap/review-screenshot-en.png`). Then, on the version page, add it under "In-App Purchases and Subscriptions" so it is reviewed with the build.
- [ ] Version page, English (U.S.): paste fields from `metadata/app-store.en.md`; upload `screenshots/ios-6.9/en/01–05.png` to the 6.9" slot and `screenshots/ipad-13/en/01.png` to the 13" iPad slot; Support URL = hosted page + `#support`; copyright "© 2026 Stefan Feher".
- [ ] Add the Romanian localization: paste `metadata/app-store.ro.md`, upload `screenshots/ios-6.9/ro/01–05.png` (the iPad slot falls back to English).
- [ ] App Review Information: no sign-in required; contact name, email and your phone number; paste the Apple notes from `compliance/review-notes.md`.
- [ ] Select the build, answer export compliance (No non-exempt encryption), Submit for Review. Choose manual or automatic release.

### Google Play
- [ ] Create a Google Play developer account (25 USD one-time) and complete identity verification. **New personal accounts must run a closed test with at least 12 testers for 14 continuous days before production access is granted**; plan for that.
- [ ] Create an upload keystore and keep it backed up outside the repo: `keytool -genkey -v -keystore ~/carnet-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. Reference it from `android/key.properties` (git-ignored) and the `signingConfigs` block in `android/app/build.gradle.kts`. Enrol in Play App Signing (default).
- [ ] Build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`.
- [ ] Create the app in Play Console: name "Carnet: Board Game Banker", default language English (United States), **Game**, **Free**.
- [ ] App content: privacy policy URL; Ads: No; App access: all functionality available; Content rating (IARC) per `compliance/age-rating.md` (expected PEGI 12 / Teen); Target audience 13–15, 16–17, 18+, "appeals to children": No; Data safety: no data collected or shared (purchases go through Google Play Billing; the app keeps only an on-device "Plus owned" flag); Financial features: none; Government/news/health: No.
- [ ] Store settings: category Game > Board, tags from `google-play.en.md`, contact email stefanflorinf@gmail.com, website optional (see item 1).
- [ ] Main store listing: paste `metadata/google-play.en.md`; upload `icon/play-store-512.png`, `graphics/feature-graphic-1024x500.png`, `screenshots/android-phone/en/01–05.png`.
- [ ] Translations > Romanian (ro): paste `metadata/google-play.ro.md`; upload `graphics/feature-graphic-1024x500.ro.png` and `screenshots/android-phone/ro/01–05.png`.
- [ ] Set up a payments profile (Setup > Payments profile) so the app can sell; then Monetize with Play > Products > One-time products > create **Carnet Plus** as in `iap/README.md` (id `carnet_plus`) and activate it. Play only lets you create products after an AAB that uses billing has been uploaded to a test track, so do this after the first closed-testing upload.
- [ ] Testing > Closed testing: upload the AAB, add 12+ testers, run 14 days; then apply for production access.
- [ ] Production: create release 1.0.0 with the release notes (`<en-US>` and `<ro>`), paste the Google notes from `compliance/review-notes.md` where asked, roll out.

## How the images were made

App captures come from `.impeccable/review/` (390 × 844 pt at 2× phones, 834 × 1194 pt tablet), the app's own review captures with original street names. Each store frame is an HTML page at the exact store pixel size, rendered with headless Brave through the DevTools protocol. Icon and feature graphic are authored as SVG/HTML and rendered the same way. Every PNG was checked with `sips` for size and alpha and inspected visually.
