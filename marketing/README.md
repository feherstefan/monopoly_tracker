# Carnet marketing kit

Marketing kit for **Carnet: Board Game Banker** (RO: **Carnet: Bancherul de joc**), in English and Romanian.

## Index

| Deliverable | English | Română |
|---|---|---|
| Landing page copy | [landing-page/copy.en.md](landing-page/copy.en.md) | [landing-page/copy.ro.md](landing-page/copy.ro.md) |
| Landing page (HTML, EN with RO toggle) | [landing-page/index.html](landing-page/index.html) | same file, `?lang=ro` or the RO button |
| TikTok / Reels / Shorts scripts (5) | [social/tiktok-reels.en.md](social/tiktok-reels.en.md) | [social/tiktok-reels.ro.md](social/tiktok-reels.ro.md) |
| Instagram carousels (5) | [social/instagram-carousels.en.md](social/instagram-carousels.en.md) | [social/instagram-carousels.ro.md](social/instagram-carousels.ro.md) |
| Launch posts: Reddit, X thread, Facebook | [social/launch-posts.en.md](social/launch-posts.en.md) | [social/launch-posts.ro.md](social/launch-posts.ro.md) |
| Creator pitch, press blurb, fact sheet | [press/creator-pitch.en.md](press/creator-pitch.en.md) | [press/creator-pitch.ro.md](press/creator-pitch.ro.md) |

### Previewing the landing page

```sh
python3 -m http.server 8931 --directory marketing/landing-page
# open http://localhost:8931/        (English)
# open http://localhost:8931/?lang=ro (Romanian)
```

The page is a single file. Its only outside request is Google Fonts (Archivo, JetBrains Mono). It picks the language from `?lang=`, then from the visitor's last choice (localStorage), then from the browser language. The store buttons are text-only "Coming soon" labels with no Apple or Google badge artwork. Swap them for real links and the official badges once the listings are live.

## Product facts (the only claims the kit makes)

- Free. No ads, no accounts, no data collection. iOS and Android: "coming to the App Store and Google Play" (no dates).
- One shared phone is the bank for physical property-trading board games.
- Vanilla: auto rent (×2 full colour set, houses/hotel, railroads, utilities × dice), mortgages + 10% interest, atomic trades (cash + deeds + jail cards), 10-second quick auction, house rules (Free Parking pot, double GO on exact landing, no rent in jail), bankruptcy, passbook with math, exact Undo with STORNO stamp. EN + RO. Optional local Wi-Fi play (one phone hosts, no internet).
- Mod Românesc: 15% rent tax (declare or evade); Fără Factură −25% (ANAF risk up); ANAF audit every 3 rounds by weighted risk, fine = hidden × 2 + 100; Șpagă 35% of fine, 50% odds, −10 per success, min 10%, fail = pay both + jail; Cămătari 15%/round, 2nd missed payment seizes cheapest street; player loans; Ciordeală 45%, steal 12% max 250, caught = you pay; Păcănele with play money 57/40/3, never on borrowed money; Dosar cu Șină; ROBOR events (Inflation, Rate Hike, Black Friday).
- Contact: stefanflorinf@gmail.com · Source: https://github.com/feherstefan/monopoly_tracker

Never invent prices, user counts, testimonials, ratings, press quotes or awards.

## Brand rules

- **Trademarks:** never write the name of any commercial board game or its publisher, hashtags included. Say "board game night" or "property-trading board games" ("seară de board games", "jocuri cu proprietăți").
- **Price:** the app and Vanilla Mode are free; Mod Românesc is free for the first game, then Carnet Plus (one-time in-app purchase, no subscription; only the host's phone needs it). EU consumer rules say "free" next to an app with in-app purchases must not mislead, so any copy that calls Mod Românesc free says "first game".
- **Satire:** Mod Românesc makes fun of bureaucracy and economic clichés, never of Romanians as a people. Keep it affectionate. If someone is offended, thank them, explain, and point to Vanilla. Don't argue.
- **Visual world:** CEC savings passbook. Bottle green #0F4D3A, mint paper #E4EEE6, violet stamp ink #5B3A8C, storno red #B3261E. Archivo + JetBrains Mono. Rubber stamps PLĂTIT / ÎNCASAT / ANAF / STORNO.
- **Romanian:** comma-below diacritics only (ș ț, not ş ţ).

## Before you post: owner checklist

1. **Street names:** resolved. The app now defaults to its own street names (Faleza Mării, Gara Mică…); the classic US names are an opt-in setting. All current captures in `.impeccable/review/` show the original names, so no cropping is needed.
2. **The app's Romanian `appTitle` string** (`lib/l10n/app_ro.arb`) still contains the trademarked game name. Change it to "Carnet: Bancherul de joc" before store submission. (Not changed here: this kit only touches `marketing/`.)
3. **The GitHub repository slug** (`monopoly_tracker`) contains the mark, and the kit links to it. Consider renaming the repo (GitHub redirects old URLs) and updating the links in this kit.
4. **Local Wi-Fi play:** shipped (commit 1aea14b): one phone hosts, others join by Bonjour discovery or address + 4-digit code, hidden ANAF stats stay private per phone. The Wi-Fi lines in the kit are accurate.
5. **Undo/STORNO:** in the current build, the struck-through STORNO lines show only until the next action and aren't saved. The copy says "the undone line is struck through and stamped STORNO" and makes no promise that it stays forever. Keep it that way.
6. Re-read every subreddit's and Facebook group's rules on the day you post.
7. Add the hosted landing page URL to the launch posts once it's live.

## Suggested 2-week launch calendar

Day 1 is the day the store listings go live (or the day you start, if you announce before launch as "coming soon"). Times are Romanian time (EET); the US audience on r/boardgames is most active in the Romanian evening.

| Day | Channel | Content | Language |
|---|---|---|---|
| **Week 0 (before Day 1)** | Hosting | Put `landing-page/index.html` online (GitHub Pages / Netlify). Fix the checklist items above. Record the app footage for all 5 reels in one session. | — |
| Day 1 (Mon) | Instagram + Facebook page | Carousel 1 "Fire the banker" + Facebook profile post | EN + RO |
| Day 1 | TikTok / Reels / Shorts | Reel 1 "The banker is always the problem" | EN, RO version as a separate post |
| Day 2 (Tue) | Reddit r/SideProject | Launch post | EN |
| Day 2 | X | Launch thread (8 tweets) | EN; RO thread 2 hours later |
| Day 3 (Wed) | TikTok / Reels | Reel 3 "ANAF at the door" | RO first, EN next day |
| Day 3 | Email/DM | First 5 creator pitches (Romanian board game creators) | RO |
| Day 4 (Thu) | Reddit r/Romania | Romanian post, with the right flair | RO |
| Day 4 | Instagram | Carousel 2 "Vanilla or Mod Românesc?" | EN + RO |
| Day 5 (Fri) | Facebook groups | 1–2 Romanian board game groups, after admin OK | RO |
| Day 5 | TikTok / Reels | Reel 2 "Undo, with receipts" (Friday game-night timing, ~18:00) | EN + RO |
| Day 6 (Sat) | Instagram Stories | Behind the scenes: a real game night with the app; poll "Vanilla or Mod Românesc?" | RO |
| Day 7 (Sun) | — | Rest. Answer comments, collect feedback, note bug reports. | — |
| Day 8 (Mon) | Reddit r/FlutterDev | Technical post | EN |
| Day 8 | Instagram | Carousel 3 "Mod Românesc glossary" | EN + RO |
| Day 9 (Tue) | Email/DM | Next 5 creator pitches (tech/app creators, some international) | EN + RO |
| Day 9 | TikTok / Reels | Reel 4 "Loan shark speedrun" | RO + EN |
| Day 10 (Wed) | Reddit r/boardgames | Post in the allowed place (megathread or standalone, per current rules) | EN |
| Day 10 | Facebook groups | 1–2 more Romanian groups + 1 international group | RO / EN |
| Day 11 (Thu) | Instagram | Carousel 4 "Things the banker no longer has to do" | EN + RO |
| Day 11 | Email | Send the press blurb + fact sheet to 3–5 Romanian tech/lifestyle sites | RO |
| Day 12 (Fri) | TikTok / Reels | Reel 5 "Trade that can't go wrong" (~18:00) | EN + RO |
| Day 12 | Email/DM | One follow-up to creators from Day 3 who didn't reply | RO |
| Day 13 (Sat) | Instagram | Carousel 5 "Built by one developer" | EN + RO |
| Day 14 (Sun) | All | Recap post: what people asked for, which house rules you'll add next. Pick the best-performing reel and plan two variations for week 3. | EN + RO |

**Every day:** reply to all comments within a few hours, log feature requests in GitHub issues, and never name a commercial board game in replies.
