# Notes for app reviewers

Paste the Apple section into App Store Connect > App Review Information > Notes, and the Google section into Play Console > App content > App access (choose "All functionality is available without special access") and, if asked, the release's notes to reviewers. Both are under Apple's 4,000-character notes limit.

Owner: the LAN steps match the shipped "Play together" flow (Host / Join, Bonjour discovery or address + 4-digit room code, undo host-only). Re-check the button names against the exact build you upload.

---

## Apple App Review: notes (English)

```text
Carnet is a free-to-download banker app for physical property-trading board games played in person. One shared phone replaces the paper money. No login, no accounts, no ads, no subscriptions, no analytics, no network server. All amounts are play money with no real-world value.

IN-APP PURCHASE: Carnet Plus (carnet_plus, non-consumable) unlocks Mod Românesc. Each device gets one Mod Românesc game free, so step 5 below works without buying. To see the purchase: start a second Mod Românesc game (Menu > New game > Mod Românesc), or tap the menu item "Carnet Plus". The sheet has "Unlock for <price>" and "Restore purchase". Plus buys rules only, never in-game money; Vanilla Mode is free in full.

HOW TO TEST (about 3 minutes)
1. Launch. On "New game", type at least two player names (e.g. Ana, Bogdan). Leave "Vanilla" selected and tap "Open the passbook" (the start button).
2. Table tab: "Pay rent" (pick payer + deed; the rent is calculated), "Pass GO", "Buy" (or Auction from the Buy sheet, 10-second clock), "Trade", "More" (tax, jail, bankruptcy). "Pass to…" ends the turn.
3. Passbook tab: every movement is listed with its math. "Undo last line" reverses it exactly and stamps the line STORNO.
4. Deeds tab: tap a deed to build, sell, mortgage or lift a mortgage.
5. Menu (•••) > New game, choose "Mod Românesc", start. This satirical Romanian mode adds:
   - Rent tax prompt after rent: declare 15% or evade (raises audit risk).
   - Deeds tab: "Fără factură" build (25% cheaper, more risk).
   - ANAF audit prompt every 3 rounds (keep tapping "Pass to…"): pay the fine or try a "Șpagă" (bribe) with shown odds.
   - "Shady business" row on the Table: Cămătar (loan shark and player-to-player loans), Ciordeală (pickpocketing), Păcănele (slot machine).
   - Dosar cu Șină (paperwork delay) and macro events such as ROBOR appear as prompts.
6. Language: tap EN/RO in the top bar.

PĂCĂNELE (SIMULATED GAMBLING)
A slot machine that uses only in-game play money: 57% lose, 40% pays 2x, 3% pays 4x, one spin per turn. It is blocked while the player owes a loan shark or has under 100. Nothing can be bought, cashed out or won. The age rating answers declare "Simulated Gambling: Infrequent/Mild". The bribery and tax-evasion mechanics are comedy about bureaucracy, not instructions.

LOCAL WI-FI PLAY (OPTIONAL)
Two devices on the same Wi-Fi network:
1. Device A: start a game, then Menu (•••) > Play together > Open the table. Allow Local Network access when iOS asks. The sheet shows an address and a 4-digit room code.
2. Device B: on the New game screen or Menu > Play together, find the table under "Tables nearby" (or type the address), enter the room code, tap Join, pick a seat or "Just watching".
3. Moves made on either device appear on both. Only the host can Undo. In Mod Românesc each phone sees only its own player's hidden figures (hidden cash, ANAF risk). Devices connect directly over the local network; nothing is sent to the internet. Local Network permission is used only for this (NSLocalNetworkUsageDescription, Bonjour service _carnet._tcp). Single-device play needs no permission.

PRIVACY
No data is collected. Games are stored on the device only. App Privacy: Data Not Collected.

TRADEMARKS
Carnet is an independent app and is not affiliated with, endorsed by or sponsored by any board game publisher. It contains no publisher logos or artwork; users play with their own physical game.

Contact: Stefan Feher, stefanflorinf@gmail.com
```

---

## Google Play review: notes (English)

```text
Carnet is a free-to-download banker app for physical property-trading board games played in person. No login or account is needed: all functionality is available immediately. No ads, no subscriptions, no data collection, no server. All amounts are play money with no real value; the app has no financial features.

IN-APP PURCHASE: Carnet Plus (carnet_plus, one-time product) unlocks Mod Românesc. Each device gets one Mod Românesc game free, so step 5 below works without buying. To see the purchase: start a second Mod Românesc game (Menu > New game > Mod Românesc), or tap the menu item "Carnet Plus". The sheet has "Unlock for <price>" and "Restore purchase". Plus buys rules only, never in-game money; Vanilla Mode is free in full.

To test: on "New game" enter two or more player names and tap "Open the passbook". Use Pay rent, Pass GO, Buy/Auction, Trade and More on the Table tab; the Passbook tab lists every movement and "Undo last line" reverses it (STORNO stamp). Menu (•••) > New game > "Mod Românesc" enables the satirical Romanian mode: rent tax declare/evade, "Fără factură" builds on the Deeds tab, ANAF audits every 3 rounds with an optional "Șpagă" bribe, and the "Shady business" row (Cămătar loans, Ciordeală pickpocketing, Păcănele slot machine).

Păcănele is a simulated slot machine using in-game money only (57% lose / 40% 2x / 3% 4x), blocked while the player owes a loan shark or has under 100. No real-money gambling, no purchasable currency, no prizes. Declared as simulated gambling in the content rating questionnaire.

Optional local Wi-Fi play: with two devices on the same Wi-Fi, Device A: Menu > Play together > Open the table (shows address + 4-digit room code). Device B: Play together > pick the table under "Tables nearby" or type the address, enter the code, Join, pick a seat. Only the host can undo; each phone sees only its own player's hidden Mod Românesc figures. Devices talk directly over the local network; no internet server. Permissions INTERNET, ACCESS_NETWORK_STATE and CHANGE_WIFI_MULTICAST_STATE are used only for this local connection and discovery.

Carnet is independent and not affiliated with, endorsed by or sponsored by any board game publisher; it contains no publisher trademarks, logos or artwork.

Contact: Stefan Feher, stefanflorinf@gmail.com
```

---

## Note pentru recenzenți (română, dacă e nevoie)

Ambele magazine cer notele în engleză; varianta de mai jos e pentru referința proprietarului sau pentru recenzenți vorbitori de română.

```text
Carnet este o aplicație gratuită de bancher pentru jocuri de societate fizice cu proprietăți, jucate față în față. Un singur telefon înlocuiește banii de hârtie. Fără cont, fără reclame, fără abonamente, fără colectare de date, fără server. Toate sumele sunt bani de joc, fără valoare reală.

ACHIZIȚIE ÎN APLICAȚIE: Carnet Plus (carnet_plus, plată unică) deblochează Modul Românesc. Fiecare dispozitiv primește un joc gratuit în Modul Românesc, deci testul funcționează fără cumpărare. Pentru a vedea achiziția: pornește un al doilea joc în Modul Românesc sau alege „Carnet Plus” din meniu. Plus cumpără doar reguli, niciodată bani din joc; Modul Clasic e gratuit în întregime.

Testare: la „Joc nou” scrie cel puțin două nume, apasă „Deschide carnetul”. Pe fila Masa: Plătește chirie, Trece de START, Cumpără/Licitație, Schimb, Mai mult. Fila Carnet arată fiecare mișcare, iar „Anulează ultima linie” o întoarce exact (ștampila STORNO). Meniu (•••) > Joc nou > „Mod Românesc”: impozit pe chirie declarat sau ocolit, construcții „Fără factură” în fila Titluri, control ANAF la fiecare 3 runde cu „Șpagă” opțională, plus rândul „Afaceri dubioase” (Cămătar, Ciordeală, Păcănele).

Păcănelele folosesc doar bani din joc (57% pierzi / 40% dublu / 3% ×4) și sunt blocate cât jucătorul are datorie la cămătar sau sub 100 numerar.

Joc pe Wi-Fi local (opțional): dispozitivul A: Meniu > Jucați împreună > Deschide masa (arată adresa și codul din 4 cifre). Dispozitivul B: alege masa din „Mese din apropiere” sau scrie adresa, introdu codul, Intră și alege locul. Doar gazda poate anula; fiecare telefon vede doar cifrele ascunse ale propriului jucător. Dispozitivele comunică direct în rețeaua locală.

Carnet este independentă și nu este afiliată cu niciun editor de jocuri de societate.

Contact: Stefan Feher, stefanflorinf@gmail.com
```
