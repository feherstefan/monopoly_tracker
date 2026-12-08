# Google Play Console store listing: English (United States), en-US

Paste each fenced block into the matching Play Console field (Grow users > Store presence > Main store listing). Lengths are checked by `validate_lengths.py` (see `LENGTHS.md`).

- Package name: `com.feherstefan.carnet`
- Developer name: Stefan Feher
- App or game: **Game**. Free, with one in-app product: **Carnet Plus** (`carnet_plus`, one-time; see `../iap/README.md`). Contains ads: **No**.

### App name (title)
<!-- limit: 30 -->
```text
Carnet: Board Game Banker
```

### Short description
<!-- limit: 80 -->
```text
The bank for board game night: auto rent, a passbook with undo, no paper money
```

### Full description
<!-- limit: 4000 -->
```text
Carnet turns one phone into the bank for your property-trading board game night. No more paper money, miscounted change or arguments about rent: every payment is worked out for you, printed in a passbook and reversible.

The bank, in one tap
• Cash, deeds and net worth for every player at a glance
• Rent calculated automatically: double rent on a full colour set, houses and hotels, railroads, utilities × dice
• Mortgages, with 10% interest to lift them
• Trades that swap cash, deeds and jail cards at once: all or nothing
• Quick auctions with a 10-second clock
• Bankruptcy to another player or to the bank, settled for you

The passbook
Every money movement prints as a line with its round and its math ("2× full set · base 50 = 100"). Someone shouts "wait, undo that"? Undo reverses it exactly and strikes the line through with a red STORNO stamp.

House rules
Free Parking pot, double cash for landing exactly on GO, no rent while the owner is in jail. Pick your starting cash and GO salary.

Mod Românesc
A loud, satirical Romanian economy layered on top of the standard rules. The jokes are big; the math stays exact.
• A 15% rent tax you can declare… or conveniently forget
• Fără Factură building: 25% off, more audit risk
• ANAF audits every 3 rounds, weighted by each player's risk. Fine = hidden amount × 2 + 100
• Șpagă: offer the auditor 35% of the fine. Odds start at 50% and drop after every success. Fail and you pay both, then go to jail
• Cămătari: loan sharks at 15% per round who seize property after the second missed payment
• Loans between players
• Ciordeală: pickpocketing at the table
• Păcănele: a slot machine that uses in-game play money only, locked while you owe a loan shark or hold under 100
• Dosar cu Șină: bureaucracy delays
• ROBOR events that shake the whole economy
Your first Mod Românesc game is free. Carnet Plus, a one-time purchase, keeps it for good, and only the host's phone needs it.

Play together over local Wi-Fi
One phone hosts the bank; the others join on the same Wi-Fi, found automatically nearby or with the host's address and a 4-digit room code. Each phone can sit as one player and keep its own Mod Românesc secrets (hidden cash, ANAF risk) to itself. Undo stays with the host. Phones talk directly to each other: no internet server, no account.

Private by design
No accounts, no ads, no subscriptions, no analytics, no tracking. Your games are stored only on your device. The optional local Wi-Fi mode talks only to devices on your own network.

English and Romanian. Light and dark themes.

Carnet is an independent companion app for property-trading board games. It is not affiliated with, endorsed by or sponsored by any board game publisher. You still need your own board, dice and tokens. All money in Carnet is play money.
```

### Release notes (version 1.0.0, "What's new")
<!-- limit: 500 -->
```text
First release of Carnet.
• One phone is the bank: cash, deeds and net worth at a glance
• Automatic rent, mortgages, trades, quick auctions and bankruptcy
• A passbook of every money movement with exact Undo
• House rules: Free Parking pot, double GO, no rent in jail
• Mod Românesc, the satirical Romanian economy
• Play together over local Wi-Fi
• English and Romanian
```
Play Console wraps release notes per language as `<en-US>…</en-US>`; paste the text between the tags.

### Category
- **App or game:** Game
- **Category:** Board

Same reasoning as the App Store (`app-store.en.md`): the app is used only during a board game and Mod Românesc adds rules of its own. Play's "Board" game category is where people browsing for board game helpers look. The alternative, App > Tools, would bury it among system utilities.

### Tags
Play Console > Store settings > Manage tags. Choose up to 5 from Google's list; these are the closest matches to pick (Google's list changes, so pick the nearest available wording):
1. Board
2. Offline
3. Family
4. Party
5. Multiplayer (local)

### Contact details (Store settings > Store listing contact details)
- **Email (required, public):** stefanflorinf@gmail.com
- **Website (optional):** https://github.com/feherstefan/monopoly_tracker
- **Phone (optional):** leave empty
- **Privacy policy URL (App content > Privacy policy):** host `legal/privacy-policy.html` (e.g. GitHub Pages) and paste its URL.

### Graphics to upload
| Asset | File | Spec |
|---|---|---|
| App icon | `icon/play-store-512.png` | 512 × 512, 32-bit PNG, ≤ 1 MB |
| Feature graphic | `graphics/feature-graphic-1024x500.png` | 1024 × 500, no alpha |
| Phone screenshots | `screenshots/android-phone/en/01.png` … `05.png` | 1080 × 2160 (2:1), 5 images |
| 7" / 10" tablet screenshots | see `screenshots/STORYBOARD.md` | optional; storyboard only |
