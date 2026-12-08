# Carnet promo: storyboard and script

**Runtime:** about 43 s (0.5 s lead-in, about 40 s of voiceover, 2.6 s end-card hold). 30 fps.
**Formats:** 1080×1920 (Reels / TikTok / Shorts) and 1920×1080 (YouTube / web), in EN and RO.
**Arc:** calm, exact **Vanilla** (mint security paper, still camera, soft pad music), then a hard switch into loud, comic **Mod Românesc** (night-green paper, shaking camera, stamp slams, an accordion riff in D harmonic minor). The math stays exact in both halves.
**Never** name the board-game brand or its owner. Say "board game night" / "seară de joc".

Scene boundaries are not hard-coded. Each scene starts 4 frames before its voiceover line, using `src/captions/{lang}.json`, so the cut lands just ahead of the voice. The timings below come from the aligned voiceover that was actually generated (EN: Killian, RO: Sandy, ElevenLabs `eleven_v4`).

| # | Scene | EN start | RO start | Look |
|---|-------|---------:|---------:|------|
| 1 | Hook | 0.0 s | 0.0 s | Bottle-green passbook cover |
| 2 | Vanilla features | 3.4 s | 3.3 s | Mint paper |
| 3 | Passbook + Undo | 11.5 s | 10.9 s | Mint paper |
| 4 | Calm | 15.5 s | 15.7 s | Mint paper, full-bleed type |
| 5 | The switch | 18.5 s | 18.7 s | Mint flips to night |
| 6 | ANAF knocks | 21.5 s | 21.7 s | Night paper |
| 7 | Șpagă | 25.2 s | 25.3 s | Night paper |
| 8 | Cămătari | 27.6 s | 27.8 s | Night paper |
| 9 | Păcănele + Ciordeală | 30.6 s | 31.0 s | Night paper |
| 10 | Payoff split | 32.7 s | 33.4 s | Night / mint split |
| 11 | End card | 36.2 s | 36.9 s | Bottle-green cover |

---

## Scene by scene

### 1. Hook (cover)
- **Visual:** passbook cover with an embossed double border and guilloché lines. A small CARNET eyebrow, then kinetic words. A phone mockup (real Table screen) swings up from below, and a violet **ÎNCASAT** stamp slams onto the screen.
- **On-screen:** EN "Board game night." / "One phone is the bank." · RO "Seară de joc." / "Un singur telefon e banca."
- **VO EN:** Board game night. One phone is the bank.
- **VO RO:** Seară de joc. Un singur telefon e banca.
- **SFX:** whoosh (phone in), stamp thud. Music: calm pad bed fades in.

### 2. Vanilla: Carnet does the math
- **Visual:** a VANILLA chip, then six passbook rows tick in one by one (label in Archivo, detail in JetBrains Mono, credit green, ruled line drawing under each). The phone floats beside them.
- **On-screen EN:** Rent · auto-calculated / Colour sets · 2× rent / Houses · Hotel · built in / Mortgages · 10% interest / Trades · cash + deeds, one swap / Auctions · 10-second clock
- **On-screen RO:** Chirii · calculate automat / Seturi de culori · chirie dublă / Case · Hotel · incluse / Ipoteci · dobândă 10% / Schimburi · bani + titluri, dintr-o mișcare / Licitații · ceas de 10 secunde
- **VO EN:** Carnet replaces the paper money and does the math. Rent, colour sets, houses, mortgages, trades, auctions.
- **VO RO:** Carnet înlocuiește banii de hârtie și face calculele. Chirii, seturi de culori, case, ipoteci, schimburi, licitații.
- **SFX:** a tick per row, then a soft coin.

### 3. Passbook and exact Undo
- **Visual:** the phone screen cross-fades to the real Passbook screen. Beside it, a ledger card with three lines. The top line ("R7 Ana passed GO +200") gets a red strike drawn through it and a red **STORNO** stamp slams down. The headline pops in under it.
- **On-screen:** EN "Undo is exact." · RO "Anulare exactă."
- **VO EN:** Every move lands in the passbook, and Undo is exact.
- **VO RO:** Fiecare mișcare intră în carnet, iar orice greșeală se anulează exact.
- **SFX:** whoosh, stamp thud.

### 4. Calm
- **Visual:** full-bleed **VANILLA** in heavy wide Archivo, then "Calm." / "Correct." The camera creeps in slowly and a violet **PLĂTIT** stamp lands. This is the stillest moment in the piece, on purpose.
- **On-screen:** EN "VANILLA · Calm. Correct." · RO "VANILLA · Calm. Corect."
- **VO EN:** That's Vanilla. Calm. Correct.
- **VO RO:** Ăsta e modul Vanilla. Calm. Corect.
- **SFX:** stamp thud.

### 5. The switch
- **Visual:** a big toggle. At about 36 % of the scene the knob snaps across, the pill turns storno red, the frame flashes white and the paper cuts to night green. A double-ruled red **MOD ROMÂNESC** stamp slams in and the camera shakes.
- **On-screen:** EN "Flip the switch" · RO "Apasă butonul", then the stamp.
- **VO EN:** Now flip the switch. Romanian Mode!
- **VO RO:** Acum apasă butonul. Mod Românesc!
- **SFX:** whoosh, switch clunk, stamp. Music: the calm bed cuts out and the 140 bpm chaos bed slams in on the flip.

### 6. ANAF knocks
- **Visual:** "KNOCK KNOCK" / "CIOC CIOC" shakes on three knuckle hits. The phone shows the real "ANAF is at the door" prompt, and a big red **ANAF** stamp slams across it. The fine formula appears in a violet mono box.
- **On-screen EN:** KNOCK KNOCK / Dodged the rent tax? / Fine = hidden × 2 + 100
- **On-screen RO:** CIOC CIOC / Ai ascuns impozitul? / Amendă = ascuns × 2 + 100
- **VO EN:** Dodge the rent tax... until ANAF knocks.
- **VO RO:** Ascunzi impozitul pe chirie... până bate ANAF-ul la ușă.
- **SFX:** three door knocks, stamp thud.

### 7. Șpagă
- **Visual:** a violet coin marked "50%" flips (squash on X) and bounces. On the fail beat it stops, a sad horn plays, a red **PLĂTIT ×2** stamp slams over the coin and the screen shakes.
- **On-screen EN:** Șpagă? / 35% of the fine · 50% odds / Fail = pay both + jail
- **On-screen RO:** Șpagă? / 35% din amendă · 50% șanse / Pică = plătești tot + pușcărie
- **VO EN:** Offer a bribe? Fifty-fifty.
- **VO RO:** Dai șpagă? Cincizeci la sută șanse.
- **SFX:** coin, fail horn, stamp.

### 8. Cămătari
- **Visual:** the phone shows the real dark Table screen with the Cămătar button (the RO cut uses the Romanian screen), and an **ÎNCASAT** stamp lands. A debt ladder ticks up: R1 300 → R2 345 (+15%) → R3 397 (+15%, red). Then the warning line.
- **On-screen EN:** Cămătari · 15% per round · Miss twice: they take your cheapest street
- **On-screen RO:** Cămătari · 15% pe rundă · Două rate ratate: îți iau cea mai ieftină stradă
- **VO EN:** Borrow from the loan sharks at fifteen percent a round.
- **VO RO:** Te împrumuți la cămătari, cu cincisprezece la sută pe rundă.
- **SFX:** coin, stamp, a tick per ladder row.
- *Math:* 300 × 1.15 = 345; 345 × 1.15 = 396.75, shown rounded as 397.

### 9. Păcănele + Ciordeală
- **Visual:** a three-reel slot machine spins with motion blur, the reels stop one after another on **2× 2× 2×**, and the frame glows mint. The odds chips show as the reels spin. At about 56 % of the scene a Ciordeală card whips in over the text and the camera jolts.
- **On-screen EN:** Păcănele · 57% lose · 40% 2× · 3% jackpot 4× → Ciordeală · 45% chance to lift 12% of their cash
- **On-screen RO:** Păcănele · 57% pierzi · 40% 2× · 3% jackpot 4× → Ciordeală · 45% șanse să șterpelești 12% din bani
- **VO EN:** Pull the slots. Pick a pocket.
- **VO RO:** Joci la păcănele. Mai ciordești ceva.
- **SFX:** reel spin with a ding, coin on the win, whoosh for the card.

### 10. Payoff: chaos vs. exact
- **Visual:** split screen (top/bottom when vertical, left/right when landscape). The chaos half is night paper with a rain of rotated PLĂTIT / ÎNCASAT / ANAF / STORNO stamps and a constant shake. The bank half is still mint paper with three neat ledger lines (−15 rent tax, −345 loan repaid, +200 GO).
- **On-screen:** EN "Chaos at the table." / "Exact math in the bank." · RO "Haos la masă." / "Matematică exactă în bancă."
- **VO EN:** Chaos at the table. Exact math in the bank.
- **VO RO:** Haos la masă. Matematică exactă în bancă.
- **SFX:** a staggered stamp barrage, coin on "exact".

### 11. End card
- **Visual:** the bottle-green cover again. A big **Carnet** wordmark, the tagline, VANILLA and MOD ROMÂNESC chips, the languages and a disclaimer. Two phones fan up (light EN Table, dark RO Table), a mint **PLĂTIT** stamp lands, and everything fades out.
- **On-screen EN:** Carnet / Board Game Banker / VANILLA · ROMANIAN MODE / English · Română / No real money involved. Ever. / Host a table over Wi-Fi. Friends join from their own phones.
- **On-screen RO:** Carnet / Bancherul de joc / VANILLA · MOD ROMÂNESC / Română · English / Fără bani reali. Niciodată. / Masă pe Wi-Fi: prietenii intră de pe telefoanele lor.
- **VO EN:** Carnet. Your board game banker. In English and Romanian.
- **VO RO:** Carnet. Bancherul de joc. În română și engleză.
- **SFX:** whoosh, stamp. The music fades over the last 1.5 s.

---

## Full voiceover text

**EN** (voice: "Killian - Clear, Warm, Upbeat & Friendly")
> Board game night. One phone is the bank. Carnet replaces the paper money and does the math. Rent, colour sets, houses, mortgages, trades, auctions. Every move lands in the passbook, and Undo is exact. That's Vanilla. Calm. Correct. Now flip the switch. Romanian Mode! Dodge the rent tax... until ANAF knocks. Offer a bribe? Fifty-fifty. Borrow from the loan sharks at fifteen percent a round. Pull the slots. Pick a pocket. Chaos at the table. Exact math in the bank. Carnet. Your board game banker. In English and Romanian.

**RO** (voice: "Sandy – Premium Voice Dynamic Expressive", a native Romanian voice with comedic range)
> Seară de joc. Un singur telefon e banca. Carnet înlocuiește banii de hârtie și face calculele. Chirii, seturi de culori, case, ipoteci, schimburi, licitații. Fiecare mișcare intră în carnet, iar orice greșeală se anulează exact. Ăsta e modul Vanilla. Calm. Corect. Acum apasă butonul. Mod Românesc! Ascunzi impozitul pe chirie... până bate ANAF-ul la ușă. Dai șpagă? Cincizeci la sută șanse. Te împrumuți la cămătari, cu cincisprezece la sută pe rundă. Joci la păcănele. Mai ciordești ceva. Haos la masă. Matematică exactă în bancă. Carnet. Bancherul de joc. În română și engleză.

All phone screens are real app screenshots that use the app's own street names (no US board-game street names). The RO cuts use the Romanian captures (`phone-table-ro`, `phone-passbook-ro`, `phone-prompt-ro`, `phone-table-ro-dark`). The EN cuts use the English ones. The end card shows the EN light screen next to the RO dark one in both languages.

The source of truth for every line is `src/script.ts`. Edit it there, then regenerate the voiceover and captions.

## Sound design

All SFX and both music beds are synthesized by `scripts/generate-sfx.mjs`. Nothing is sampled or downloaded.

| File | What |
|------|------|
| `stamp.wav` | Pitched-down thump plus a paper slap and a handle rattle |
| `knock.wav` | Three knuckle knocks on wood |
| `coin.wav` | Two-hit "ka-ching" bell |
| `spin.wav` | Slot-reel clicks that slow down, then a ding |
| `whoosh.wav` | Filtered noise sweep |
| `tick.wav` | Mechanical tick |
| `switch.wav` | Lever click plus a thunk |
| `fail.wav` | Two-note "wah-wah" horn |
| `bed-calm.wav` | 96 bpm Cmaj7–Am7–Fmaj7–G pad and plucks (10 s loop) |
| `bed-chaos.wav` | 140 bpm D harmonic-minor accordion riff, bass, claps (6.9 s loop) |

The music beds sit at 0.2 volume under the voiceover, and at 0.38 when there is no voiceover.
