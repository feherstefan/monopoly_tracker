# Launch posts — EN

Reddit, X/Twitter and Facebook copy for **Carnet: Board Game Banker**, written in the developer's voice.

**Rules for every post**
- Be transparent: "I made this", one developer, free, no ads, no accounts, no data collection.
- Never name a commercial board game or publisher, in titles, bodies, comments, alt text or hashtags. If a commenter names one, don't repeat it; reply with "classic property-trading board games".
- No numbers we don't have (downloads, users, ratings). No dates. Store line: "coming to the App Store and Google Play."
- Answer every comment in the first 2–3 hours. Thank critics. Never argue about Mod Românesc; explain it's satire of bureaucracy and Vanilla exists.
- Before posting on Reddit, **re-read each subreddit's sidebar and pinned rules that day.** Self-promotion rules change, and the notes below are guidance, not a guarantee.

Links used below:
- Source: https://github.com/feherstefan/monopoly_tracker
- Contact: stefanflorinf@gmail.com
- Landing page: (add the URL once `landing-page/index.html` is hosted)

---

## Reddit

### r/boardgames

**Norms to respect:** r/boardgames is strict about self-promotion. Typical expectations: be an active participant first, disclose that you're the developer, and prefer the sub's designated threads for app/self-promo if they exist (check for a weekly or "Self-promotion"/"Designer" thread). Do not post a standalone ad. If standalone posts by creators aren't allowed, post the short version in the relevant megathread. Do not include store links that don't exist yet.

**Title:** I made a free "bank" app for property-trading board game nights: one phone replaces the paper money (no ads, no accounts)

**Body:**
Hi all, I'm the developer, so full disclosure up front: this is my own app.

At our game nights the property-trading games always slowed down at the same point: one person stuck being the banker, counting paper money, looking up rent on tiny cards and refereeing trades. So I built **Carnet**, a companion app where one shared phone is the bank. The board, dice and tokens stay physical; only the money moves to the phone.

What it does:
- **Auto rent:** double for a full colour set, houses/hotel, railroads by count, utilities × dice
- **Mortgages** with 10% interest to buy back (mortgaged deeds don't collect rent)
- **Atomic trades:** cash + deeds + get-out-of-jail cards on both sides, all at once or nothing
- **Quick auction** with a 10-second clock
- **House rules:** Free Parking pot, double GO on an exact landing, no rent in jail
- **Bankruptcy** to a creditor or the bank
- **A passbook** that logs every movement with its math, and an **exact Undo** that strikes the line through with a red STORNO stamp instead of deleting it
- Optional **play together over local Wi-Fi** (one phone hosts, no internet)
- English and Romanian

There's also an optional **Mod Românesc**, a satirical Romanian economy layer (dodgeable rent tax, tax audits, bribes, loan sharks, slot machines with play money). Vanilla mode is plain and fast if that's not your table's thing.

It's free, no ads, no accounts, no data collection. Coming to the App Store and Google Play. The code is on GitHub: https://github.com/feherstefan/monopoly_tracker

I'd genuinely like feedback from people who play these games a lot: **which house rules does your table use that I should support?**

---

### r/Romania

**Norms to respect:** r/Romania has its own rules on self-promotion and language; posts are often expected in Romanian, and promotional posts may be restricted to specific flairs or threads. Check the rules, use the right flair (or the weekly/self-promo thread if required), and post the **Romanian version from `launch-posts.ro.md`**. An English fallback is below only if the sub explicitly allows English posts.

**Title (EN fallback):** I made a board game banking app with a "Mod Românesc": ANAF audits, șpagă, cămătari and the dosar cu șină. Free, no ads

**Body (EN fallback):**
Disclosure: I'm the developer.

Carnet replaces the paper money at property-trading board game nights: one phone is the bank. And since it's made here, it has a **Mod Românesc**:
- 15% rent tax you can declare or "forget"
- *Fără Factură* building, 25% off, ANAF risk goes up
- ANAF audits every 3 rounds; fine = hidden × 2 + 100
- *Șpagă*: 35% of the fine, 50% odds, worse each time it works; fail and you pay both and go to jail
- *Cămătari* at 15% per round; miss two payments and they take your cheapest street
- *Ciordeală*, *Păcănele* with play money, *Dosar cu Șină*, ROBOR events

It's affectionate satire of bureaucracy, not of people. Free, no ads, no accounts. Coming to the App Store and Google Play. Code: https://github.com/feherstefan/monopoly_tracker

What other bureaucratic absurdity should go in the next update?

---

### r/FlutterDev

**Norms to respect:** r/FlutterDev welcomes "I built this" posts when they share something useful for other developers. Lead with the technical story, not the marketing. Link the source.

**Title:** Open-source Flutter app: a deterministic game-bank engine with exact undo, a rule-layer architecture and ARB localisation (EN/RO)

**Body:**
I've been building **Carnet**, a Flutter app that acts as the bank for physical property-trading board games, and the code is public: https://github.com/feherstefan/monopoly_tracker

A few things that might be interesting to other Flutter devs:
- **Pure-Dart domain layer.** The game engine is plain Dart with no Flutter imports, so the rules are unit-tested like a rulebook.
- **Rule layers.** A second game mode ("Mod Românesc", a satirical economy with taxes, audits, loans, events) is implemented as a layer of hooks on top of the base engine instead of a fork, so the vanilla rules stay clean.
- **Deterministic randomness.** Random outcomes (audits, bribes, slots) go through an injectable random source, which keeps tests reproducible.
- **Immutable state + exact undo.** The engine maps `GameState -> GameState`, so undo restores the previous snapshot exactly (a deep undo stack). The ledger lines that were reversed are shown struck through with a STORNO stamp, so the table sees what changed.
- **Localisation** through `flutter_localizations` and ARB files, English and Romanian, switchable mid-game.
- **Material 3 theming** with a custom "savings passbook" look (Archivo + JetBrains Mono, bottle green and mint).

It's free, no ads, no accounts, no analytics. Coming to the App Store and Google Play.

Happy to answer questions about the architecture, and I'd welcome code review on the engine.

> Owner: check that each technical bullet still matches the current code before posting (these were written from the repository's structure: `lib/domain/engine/rule_layer.dart`, `random_source.dart`, `lib/l10n/*.arb`).

---

### r/SideProject

**Norms to respect:** self-promotion is the point of r/SideProject, but posts do better with a story and a specific ask. Disclose, be concise, reply to everyone.

**Title:** I built a free app that replaces paper money at board game night, plus a satirical "Romanian economy" mode with tax audits and bribes

**Body:**
**What:** Carnet, one shared phone becomes the bank for property-trading board games. Auto rent, trades, auctions, mortgages, house rules, bankruptcy, a passbook that logs every movement with its math, and an exact Undo that stamps the line STORNO.

**The twist:** an optional *Mod Românesc*. You can dodge the 15% rent tax, build without an invoice, get audited by ANAF every 3 rounds, try a bribe (50% odds), borrow from loan sharks at 15% per round, pickpocket other players and play slots with play money. All with exact, undoable math.

**Business model:** none. Free, no ads, no accounts, no data collection.

**Stack:** Flutter, one codebase for iOS and Android. Open source: https://github.com/feherstefan/monopoly_tracker

**Status:** coming to the App Store and Google Play.

**Ask:** what would make you actually use this at your next game night instead of the paper money?

---

### Other subreddits to consider (check rules first)

- Mobile app subs that accept new-app posts, only **after** the store listings are live (posting without a working link usually gets removed).
- Local Romanian city subs (e.g. Bucharest, Cluj) only if they allow self-promotion; use the Romanian text.
- Do **not** cross-post the same text to many subs on the same day; space them out (see the calendar in `../README.md`).

---

## X / Twitter thread

**1/**
I built a bank for board game night.
One phone replaces the paper money. Rent calculates itself, every coin goes in a passbook, and Undo stamps the mistake STORNO instead of hiding it.
It's called Carnet. Free, no ads, no accounts. 🧵
*(Media: screen recording of a rent payment + passbook scroll, 10s)*

**2/**
The problem: in property-trading board games, one person stops playing and becomes the accountant. Counting notes, looking up rent on tiny cards, refereeing trades.
Carnet does that job. The board, dice and tokens stay on the table.

**3/**
What's in it:
• auto rent (full sets ×2, houses, hotels, railroads, utilities × dice)
• mortgages, 10% interest
• trades with cash + deeds + jail cards, all at once or nothing
• 10-second auctions
• Free Parking pot and other house rules
• bankruptcy
*(Media: Trade screen screenshot)*

**4/**
My favourite part: the passbook.
Every movement is a line with its math ("1 house = 90"). Undo reverses it exactly, and the undone line is struck through with a red STORNO stamp.
Honest books, even at 1am.
*(Media: passbook screenshot with STORNO)*

**5/**
And then there's Mod Românesc. 🇷🇴
A satirical Romanian economy on top of the same exact math:
• 15% rent tax you can "forget"
• ANAF audits every 3 rounds
• șpagă: 50% odds
• loan sharks at 15% per round
• slots with play money only
*(Media: the "ANAF is at the door" dialog)*

**6/**
It's affectionate satire of bureaucracy, the kind of joke Romanians make about their own paperwork. If your table wants none of it, Vanilla mode is clean and fast.

**7/**
Privacy: no accounts, no ads, no analytics, no data collection. Works offline. Optional play-together over local Wi-Fi, no internet.
English and Romanian.

**8/**
Carnet is coming to the App Store and Google Play.
It's open source, built with Flutter: https://github.com/feherstefan/monopoly_tracker
Feedback: stefanflorinf@gmail.com
Which house rule does your table swear by?

> Note: the two emoji in tweets 1 and 5 (🧵, 🇷🇴) are optional; remove them if you prefer a plain voice.

---

## Facebook

### Personal profile / page post (EN)

Board game night problem: somebody always ends up as the banker, counting paper money and arbitrating every rent dispute instead of playing.

I built a fix. **Carnet** turns one phone into the bank for property-trading board games. Rent is calculated for you, trades happen all at once or not at all, auctions have a 10-second clock, and every single movement goes into a passbook with the math shown. Made a mistake? Undo, and the line gets a red STORNO stamp so everyone sees what changed.

There's also **Mod Românesc**: an optional, very silly Romanian economy with tax audits, bribes and loan sharks. Play money only.

Free. No ads. No accounts. No data collected. English and Romanian.
Coming to the App Store and Google Play. If you want to know when it's out, comment or message me.

Code: https://github.com/feherstefan/monopoly_tracker

### Board game groups (international, EN)

**Before posting:** read each group's rules; many only allow promotion on specific days or with admin approval. Message an admin first if unsure: "Hi, I'm an independent developer and made a free, ad-free banking app for property-trading board games. Would it be OK to share it in the group?"

**Post:**
Hi everyone, I'm an indie developer and a long-time player. Sharing something I made, with the admins' OK.

**Carnet** is a free app that replaces the paper money in property-trading board games. One phone is the bank: auto rent, mortgages, trades, quick auctions, house rules (Free Parking pot, double GO, no rent in jail), bankruptcy, and a passbook of every transaction with exact undo.

No ads, no accounts, no data collection. Coming to the App Store and Google Play.

Question for the group: which house rules do you play with? I'd like to support the common ones properly.

### Romanian board-game groups

Use the Romanian post in `launch-posts.ro.md`. Search Facebook for groups with terms like "board games România", "jocuri de societate", "boardgames Cluj / București / Iași / Timișoara", "seri de board games". Ask the admin first.
