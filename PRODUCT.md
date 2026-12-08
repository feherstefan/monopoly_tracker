# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

(One Flutter codebase themed through Material 3 on every target: Android, iOS, web, macOS, Windows, Linux. On iPhone it still owes iOS its guarantees: safe-area insets, edge-swipe back, Reduce Motion.)

## Users

A group of friends or family playing a physical property-trading board game around a table. One player, the banker, runs the app on a single shared device: a phone in hand, sometimes passed around, sometimes a tablet lying on the table. They want to stop counting paper money and stop arguing about rent.

## Product Purpose

A banking and rules companion that replaces paper money and speeds up a physical board game. It tracks cash, property ownership, rent, mortgages, trades, auctions and bankruptcies, with a full transaction log and reliable undo. Success means a turn's money moves in one or two taps and nobody at the table disputes the numbers.

## Positioning

Two game modes on one engine. **Vanilla Mode** is a faithful, fast bank for standard rules plus common house rules. **Romanian Mode** layers a satirical Romanian economy on top: income tax you can evade, "Fără Factură" building, ANAF audits, "Șpagă" bribes, "Cămătari" loan sharks, player-to-player loans, "Ciordeală" pickpocketing, "Păcănele" slots, "Dosar cu Șină" bureaucracy delays and ROBOR/IRCC macro events, all with exact, deterministic math.

## Operating Context

- Played face to face around a physical board. The app is the bank, not the board: dice, tokens and movement stay physical.
- One shared device with no accounts and no network sync. Hidden player state (audit risk, evaded total) is visible to whoever holds the device. That is accepted.
- Sessions last 1–4 hours, often in the evening, sometimes with drinks on the table. Glanceable numbers and big targets matter.
- Interrupts happen constantly ("wait, undo that").

## Capabilities and Constraints

- Flutter, multi-language through `flutter_localizations` and ARB files. English and Romanian ship first, and more languages must be easy to add.
- Vanilla: starting cash 1,500, GO 200, leaderboard of liquid cash vs net worth, auto-rent (2× for full sets, houses/hotel, railroad and utility multipliers), mortgages with 10% unmortgage interest that block rent, an atomic trade builder (cash + properties + Get Out of Jail cards), a transaction log with undo, a quick auction timer, house rules (Free Parking pot, double GO on an exact landing, no rent in jail) and bankruptcy transfers to a creditor or the bank.
- Romanian Mode math is specified exactly in the original brief and must be implemented exactly as written (tax 15%, audit every 3 rounds weighted by risk, bribe 35% of the fine, loan sharks 15% per round, pickpocketing 45%, slots 57/40/3, macro event every 6 rounds lasting 2).
- Guardrails: no gambling while you hold a loan-shark loan or have under 100 cash, and no new loan-shark loan until the current one is repaid.
- Board data: the classic US board (`assets/properties.json`).
- Game state should survive the app closing (persisted locally).

## Brand Commitments

- Romanian Mode's voice is **loud and comedic**: exaggerated jokes, meme energy and sound-effect energy in the copy. The game math stays serious and exact.
- Vanilla Mode's voice is clear and quick.

## Evidence on Hand

- `assets/properties.json`: the classic board's prices, rents, house costs and groups.
- No logo, brand assets, screenshots or users yet. Do not fabricate them.

## Product Principles

1. Money moves in one or two taps. The banker is never the bottleneck at the table.
2. The numbers are always right and always reversible: every change is logged and undoable.
3. Romanian Mode is a layer, not a fork. Vanilla stays clean, and the satire never makes the math unclear.
4. Readable across the table: key figures are large, high-contrast and glanceable.
5. One device, many hands: no hidden settings, and destructive actions confirm.

## Accessibility & Inclusion

Large touch targets (48dp+), system text scaling respected, and colour never the only carrier of meaning (property colour groups also carry names). Reduce Motion honored.
