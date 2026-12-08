# Carnet Plus: the in-app product

One product, the same id on both stores. The app looks it up by this id (`lib/data/billing.dart`), so it must match exactly.

| | |
|---|---|
| Product id | `carnet_plus` |
| Apple type | Non-consumable |
| Google type | One-time product (Play Console > Monetize with Play > Products > One-time products) |
| Suggested price | €2.99 base. Check the Romanian price the stores generate; 14.99 lei is the target if the storefront prices in lei. |
| Unlocks | Mod Românesc. Vanilla Mode stays free. Every device gets one Mod Românesc game free before the lock. |
| Who needs it | Only the device that starts the game. Phones that join over Wi-Fi play whatever the host runs. |

## Store listing text

Apple: display name ≤ 30 characters, description ≤ 45. Google: name ≤ 55, description ≤ 200.

**English**
- Name: `Carnet Plus`
- Apple description: `Unlocks Mod Românesc for good.`
- Google description: `Unlocks Mod Românesc, the satirical Romanian rules (rent tax, ANAF audits, șpagă, cămătari, păcănele), for good. One payment. Vanilla Mode stays free.`

**Română**
- Nume: `Carnet Plus`
- Descriere Apple: `Deblochează Modul Românesc pe viață.`
- Descriere Google: `Deblochează Modul Românesc, regulile satirice (impozit pe chirie, ANAF, șpagă, cămătari, păcănele), pe viață. O singură plată. Modul Clasic rămâne gratuit.`

## Review screenshot

App Store Connect asks for one screenshot of the purchase screen with each new in-app purchase: `review-screenshot-en.png` (1170 × 2532). `review-screenshot-ro.png` is the Romanian version.

To recapture, build the web app with the pretend store, which is only turned on by this flag:

```bash
flutter build web --dart-define=CARNET_DEMO_STORE=true -o build/web_demo
```

## Testing a real purchase

- **Google Play:** add your Google account under Settings > License testing in Play Console, upload a build to internal testing, and install it from the testing link. License testers are not charged. Purchases must be acknowledged within 3 days or Play refunds them; the app does this as soon as the store confirms.
- **Apple:** create a Sandbox tester in App Store Connect (Users and Access > Sandbox), sign in with it under Settings > App Store > Sandbox Account on a device, and run a TestFlight or Xcode build.
- Check: buy, then reinstall. Android restores Plus by itself at launch; on iOS, tap Menu > Carnet Plus > Restore purchase.

## How the app decides

- `plus.owned`: set when the store confirms a purchase or restore. Kept on the device.
- `plus.trialUsed`: set when a Mod Românesc game starts without Plus.
- Builds without a store (web, Windows, Linux) count Plus as owned. Nothing is sold there.
- No server and no receipt validation. Google Play and StoreKit check the purchase themselves; for a €3 unlock, server checks aren't worth the cost and the privacy trade-off.
