# Screenshot storyboard

Story in five frames: **the bank in your hand → every coin is on the record → every deed in one list → Mod Românesc turns it into satire → ANAF knocks.** Frames 1–2 carry the sale (most people never swipe past the third), so they lead with the bank and the passbook; the satire mode arrives at 4–5 as the twist.

All frames use only the app's own current review captures from `.impeccable/review/` (copied unchanged into `source/`). They show the app's original street names (Strada Fântânii, Gara Mică, Bulevardul Teatrului…), never the classic US names.

| Set | Folder | Size | Status |
|---|---|---|---|
| iPhone 6.9" | `ios-6.9/en/01–05.png`, `ios-6.9/ro/01–05.png` | 1320 × 2868 | rendered |
| Android phone | `android-phone/en/01–05.png`, `android-phone/ro/01–05.png` | 1080 × 2160 (2:1, the tallest ratio Play accepts) | rendered |
| iPad 13" | `ipad-13/en/01.png` | 2064 × 2752 | rendered (1 frame, EN; App Store Connect reuses it for the RO localization) |
| Android 7" / 10" tablet | n/a | 1920 × 1080 / 2560 × 1440 | storyboard only (optional on Play) |

Apple scales the 6.9" set down for every smaller iPhone and the 13" iPad set for smaller iPads, so no other sizes are required. The iOS project targets iPhone and iPad (`TARGETED_DEVICE_FAMILY = "1,2"`), which is why at least one iPad screenshot is required.

## Frames

Copy lives in `templates/copy.json` (the renderer's single source). The rotated teller stamp in the caption band stays Romanian on English frames on purpose, as the app's own passbook stamps do.

| # | Stamp | Source (EN / RO) | App screen and state | EN headline / subtext | RO headline / subtext |
|---|---|---|---|---|---|
| 01 | ÎNCASAT (violet) | `phone-table.png` / `phone-table-ro.png` | **Table**, light theme, round 7, Ana's turn, cash 848, chips (deeds, ANAF risk, hidden, pot), action grid, "Shady business" row, player list | **Leave the paper money in the box** / One phone is the bank. Rent worked out for you, cash and net worth at a glance. | **Banii de hârtie rămân în cutie** / Un singur telefon e banca. Chiria se calculează singură, numerar și avere dintr-o privire. |
| 02 | STORNO (red) | `phone-passbook.png` / `phone-passbook-ro.png` | **Passbook** after Undo: the top line struck through in red with the STORNO stamp, older lines with their math and PLĂTIT/ÎNCASAT/ANAF stamps | **Every coin, on the record** / Each move prints with its math. Undo strikes it out: STORNO. | **Fiecare ban, trecut în carnet** / Fiecare mișcare apare cu calculul ei. Anulezi? Se taie: STORNO. |
| 03 | PLĂTIT (violet) | `phone-deeds.png` / `phone-deeds-ro-dark.png` | **Deeds** by colour group with the player filter; one mortgaged deed (EN light, RO dark theme) | **Every deed, sorted by colour** / Owners, mortgages and prices for the whole board, filtered by player. | **Toate titlurile, pe culori** / Proprietari, ipoteci și prețuri pentru toată tabla, filtrate pe jucător. |
| 04 | FĂRĂ FACTURĂ (violet) | `phone-table-dark.png` / `phone-table-ro-dark.png` | **Table in Mod Românesc, dark theme**: inflation banner, ANAF risk and Hidden chips, Cămătar / Ciordeală / Păcănele | **Mod Românesc: the satire mode** / Rent tax you can dodge, loan sharks, bribes, pickpockets. The math stays exact. | **Mod Românesc, ca la noi** / Impozit pe care îl poți ocoli, cămătari, șpagă și ciordeală. Calculul rămâne exact. |
| 05 | ANAF (red) | `phone-prompt.png` / `phone-prompt-ro.png` | **ANAF audit prompt** over the table: 52 found, fine 245, "Pay the fine · 245" and "Șpagă · 86 · 50% odds" | **ANAF is at the door** / Pay the fine or risk a șpagă. If the bribe fails, it's jail. | **A venit ANAF-ul** / Plătești amenda sau încerci o șpagă. Dacă nu ține, direct la pârnaie. |
| iPad 01 | ÎNCASAT (violet) | `tablet.png` | **Two-pane tablet layout**: navigation rail, Table left, Passbook right | **The whole bank on one table** / Players, cash and the passbook side by side. Rent, trades, auctions and undo in one tap. | (EN capture only; no RO tablet capture exists yet) |

### Frames to add when matching captures exist
Ask for these captures in `.impeccable/review/` (390 × 844 pt at 2×, EN and RO, original street names) and add them to `copy.json`; the layout needs no change.

| Wanted frame | Screen/state | EN headline / subtext | RO headline / subtext |
|---|---|---|---|
| Rent | Pay rent sheet, a full-set deed selected, "Pay 100" | **Rent, worked out for you** / Full sets pay double. Houses, hotels, railroads and utilities × dice. | **Chiria se calculează singură** / Set complet = dublu. Case, hoteluri, gări și utilități × zaruri. |
| Trade | Trade builder with cash + deeds on both sides, "Swap everything" enabled | **Trades that can't go half-wrong** / Cash, deeds and jail cards swap in one tap. All or nothing. | **Schimburi fără scandal** / Bani, titluri și cărți de ieșire din închisoare, dintr-o atingere. Totul sau nimic. |
| Auction | Auction sheet mid-bid with the ring clock | **Going, going, gone in 10 seconds** / Quick auctions with a live clock. Highest bid takes the deed. | **Licitație pe ceas: 10 secunde** / Cine dă mai mult ia titlul. Ceasul nu așteaptă pe nimeni. |
| Play together | Host sheet: address, 4-digit room code, "Phones at the table" | **Play together over local Wi-Fi** / One phone keeps the bank, the others join on the same Wi-Fi. No internet, no account. | **Jucați împreună pe Wi-Fi** / Un telefon ține banca, celelalte intră din același Wi-Fi. Fără internet, fără cont. |
| House rules | New game: names, Mod Românesc selected, house-rule switches | **Your table, your house rules** / Free Parking pot, double GO, no rent in jail. No accounts, no ads. | **Masa ta, regulile tale** / Pușculiță la Parcare, dublu la START, fără chirie din pârnaie. Fără cont, fără reclame. |

The Păcănele slot sheet is deliberately left out: leading with it would invite a gambling reading of the app (see `compliance/age-rating.md`).

## Layout system

The frame is a CEC passbook opened flat: a **security-paper caption band on top**, the **bottle-green cover below** holding the device.

- **Caption band:** full width, mint security paper `#E4EEE6` with a fine guilloché tile (`templates/guilloche-paper.svg`, bottle-green strands at 10%). Closed by a heavy bottle-green rule (10 px at 1320 wide) and a thin inner rule 16 px above it, like a passbook page footer.
  - Label "CARNET": JetBrains Mono SemiBold, tracking 0.14em, bottle green `#0F4D3A`.
  - Stamp: top right, rotated −7°, Archivo ExtraBold caps, tracking 0.16em, 6 px border in the stamp colour (violet `#5B3A8C` or storno red `#B3261E`), 92% opacity.
  - Headline: Archivo weight 820, line-height 1.02, tracking −0.025em, ink `#1A2420`, balanced wrap, max 2 lines.
  - Subtext: Archivo Medium, line-height 1.28, `#33443D`, max 3 lines.
- **Cover:** bottle green `#0F4D3A` with the mint guilloché tile at 6% (`templates/guilloche-green.svg`).
- **Device:** a neutral ink (`#1A2420`) rounded slab with no brand-specific hardware (no notch, no buttons), so one frame passes on both stores; drop shadow `0 40px 90px rgba(0,0,0,.38)` scaled to canvas. The capture fills it edge to edge with rounded corners, never retouched.

| Element | iPhone 6.9" 1320 × 2868 | Android phone 1080 × 2160 | iPad 13" 2064 × 2752 |
|---|---|---|---|
| Caption band height / side padding | 760 / 100 | 580 / 76 | 800 / 140 |
| Label / stamp / headline / subtext (px) | 38 / 40 / 112 / 50 | 30 / 32 / 88 / 40 | 44 / 46 / 120 / 54 |
| Device top / bottom margin | 830 / 56 | 632 / 44 | 864 / 64 |
| Bezel / outer radius / screen radius | 22 / 112 / 90 | 16 / 70 / 54 | 28 / 72 / 46 |
| Screen size (centred) | 896 × 1938 | 671 × 1452 | 1235 × 1768 |
| Source capture | 780 × 1688 (390 × 844 pt @2×) | same | 1668 × 2388 (834 × 1194 pt @2×) |

### Android tablets (optional on Play), storyboard only
| Size | Canvas | Layout |
|---|---|---|
| 7" | 1920 × 1080 landscape | Caption as a **left column** 680 px wide on security paper (label 28, stamp 30, headline 76, subtext 34); green cover on the right with a landscape device slab (bezel 16, radius 48) holding a landscape two-pane capture |
| 10" | 2560 × 1440 landscape | Same as 7" scaled ×1.333: caption column 900 px, headline 100, subtext 46, bezel 20, radius 60 |
| Frames | 01, 02, 04, 05 once landscape captures exist in `.impeccable/review/` |

## How to regenerate

```sh
cd store-launch/screenshots/templates
./render.sh                      # all 21 PNGs
./render.sh 'ios-6.9-ro-0*'      # a subset
```
`build_frames.py` writes one HTML template per frame into `templates/frames/` (exact pixel size, deviceScaleFactor 1); `render.sh` serves the repository root on port 8812 and screenshots each page with headless Brave through the DevTools protocol (`cdp_shot.mjs`). To refresh the app captures, copy the newer files from `.impeccable/review/` into `source/` under the same names.
