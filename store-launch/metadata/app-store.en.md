# App Store Connect metadata: English (U.S.)

Paste each fenced block into the matching App Store Connect field. Lengths are checked by `validate_lengths.py` (see `LENGTHS.md`).

- Bundle ID: `com.feherstefan.carnet`
- SKU (suggested): `carnet-ios-001`
- Primary language: English (U.S.). Add Romanian as a second localization (`app-store.ro.md`).
- Developer / seller name: Stefan Feher
- Price: Free. In-app purchase: **Carnet Plus** (`carnet_plus`, non-consumable; see `../iap/README.md`).

### Name
<!-- limit: 30 -->
```text
Carnet: Board Game Banker
```

### Subtitle
<!-- limit: 30 -->
```text
Paper-free bank for game night
```

### Promotional Text
<!-- limit: 170 -->
```text
Ditch the paper money. One phone runs the bank: rent worked out for you, every coin in a passbook you can undo, and Mod Românesc for satirical chaos.
```

### Description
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

### Keywords
<!-- limit: 100 -->
Comma-separated, no spaces after commas. Words already in the name or subtitle (carnet, board, game, banker, paper, free, bank, night) are left out because Apple indexes those fields anyway.
```text
property,trading,rent,calculator,money,tracker,family,party,dice,auction,mortgage,ledger,tabletop
```

### What's New in This Version (1.0)
<!-- limit: 4000 -->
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
Note: App Store Connect does not show "What's New" for the very first version of an app; keep this text for the first update or paste it if the field is offered.

### URLs
- **Support URL (required):** host `legal/privacy-policy.html` (e.g. GitHub Pages) and paste its URL followed by `#support`. The page has a Support section with the contact email, which satisfies Apple's requirement for a page with contact information.
- **Marketing URL (optional):** `https://github.com/feherstefan/monopoly_tracker`
- **Privacy Policy URL (required):** the same hosted `privacy-policy.html` URL (without the anchor).

### Category
- **Primary category:** Games
  - **Game subcategories:** Board, Family
- **Secondary category:** Utilities

**Why Games > Board and not Utilities as primary.** Apple asks for the category that best describes the app's main function and where people will look for it. Carnet is only ever used while playing a board game, and it adds gameplay of its own: Mod Românesc introduces taxes, audits, bribes, loans, pickpocketing and a play-money slot machine that are rules, not bookkeeping. People search for a "board game banker" next to board games, not next to file managers and calculators. Putting Utilities as the secondary category still lets it surface for "calculator/tracker" browsing. If App Review ever argues the app is not a game, switching the primary category to Utilities needs no binary change.

### Age Rating
Expected result: **13+** (the questionnaire computes it; see `compliance/age-rating.md` for every answer). Driven by "Simulated Gambling: Infrequent/Mild" (the Păcănele slot machine uses play money only) and mild satire of bribery and tax evasion.

### Copyright
```text
© 2026 Stefan Feher
```

### Review contact (App Review Information)
- First/last name: Stefan Feher
- Email: stefanflorinf@gmail.com
- Phone: (enter your own; App Store Connect requires it and it is never shown publicly)
- Sign-in required: **No**
- Notes: paste the Apple section of `compliance/review-notes.md`.
