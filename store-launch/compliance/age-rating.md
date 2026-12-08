# Age rating, content rating and privacy declarations

Answers for every questionnaire both stores ask before release. Where a store computes the result itself, the "expected" value is what these answers should produce; the store's computed value is the one that counts.

Facts these answers rest on (check them against the final build before submitting):
- One in-app purchase: Carnet Plus, a non-consumable unlock for Mod Românesc. No consumables, no currency, no loot boxes.
- No accounts, no ads, no analytics or crash-reporting SDKs, no servers. Games are saved in local storage on the device.
- Optional LAN mode ("Play together"): devices on the same Wi-Fi exchange game state directly over plain WebSocket + Bonjour/mDNS (`_carnet._tcp`). No internet traffic. No chat or free-text messaging: the only typed text that travels is player names.
- Mod Românesc contains **Păcănele**, a slot machine played with in-game play money only (57% lose / 40% pays 2× / 3% pays 4×; one spin a turn; blocked while the player owes a loan shark or holds under 100). No real money can enter or leave. No prizes.
- Satire of bribery (Șpagă), tax evasion, loan sharks and pickpocketing, all as cartoonish game mechanics with no violence or crude language.

---

## 1. Apple App Store: age rating questionnaire

App Store Connect > App Information > Age Rating. (Apple's current questionnaire, introduced in 2025, produces 4+, 9+, 13+, 16+ or 18+.)

| Question | Answer | Note |
|---|---|---|
| Cartoon or Fantasy Violence | None | |
| Realistic Violence | None | |
| Prolonged Graphic or Sadistic Realistic Violence | None | |
| Guns or Other Weapons | None | |
| Profanity or Crude Humor | None | Romanian slang such as "pârnaie" (jail) is colloquial, not profane. Owner: confirm no stronger jokes were added to the RO strings. |
| Mature or Suggestive Themes | **Infrequent/Mild** | Satire of bribery and tax evasion in Mod Românesc. |
| Horror/Fear Themes | None | |
| Sexual Content or Nudity / Graphic Sexual Content and Nudity | None | |
| Alcohol, Tobacco, or Drug Use or References | None | |
| Medical or Treatment Information | None | |
| **Simulated Gambling** | **Infrequent/Mild** | Păcănele: optional, inside one mode, play money only. |
| Contests | None | |
| Gambling (real money) | **No** | |
| Loot boxes | No | |
| Unrestricted Web Access | No | No web view, no browser. |
| User-Generated Content | No | Player names are typed by the people at the table and shown only on their own devices on the same Wi-Fi; nothing is published. |
| Messaging and Chat | No | |
| Advertising | No | |
| Age Assurance / Parental Controls | No / No | |
| Made for Kids | **No** | Do not enrol in the Kids category. |

**Expected rating: 13+.** Under Apple's previous scheme, "Simulated Gambling: Infrequent/Mild" alone produced 12+; the 2025 scheme maps it to 13+. If App Store Connect shows something else, keep the answers truthful and accept the computed value. Do not lower "Simulated Gambling" to None: a slot machine played for pretend money is exactly what that question covers, and an inaccurate rating answer is a rejection reason (Guideline 2.3.6).

## 2. Apple App Store: App Privacy ("nutrition label")

App Store Connect > App Privacy > Data Types: **"No, we do not collect data from this app."** Result shown on the store: **Data Not Collected**.

Why this is accurate: Apple defines "collect" as transmitting data off the device in a way that lets the developer or third parties access it beyond servicing a request in real time. Game data stays on the device; in LAN mode it goes only to other players' devices on the same local network, never to the developer or a third party.

Also required:
- **Privacy Policy URL:** the hosted `legal/privacy-policy.html`.
- **Privacy manifest** (`PrivacyInfo.xcprivacy`): the iOS project does not have one yet. Add it to `ios/Runner` with `NSPrivacyTracking = false`, no tracking domains, no collected data types, and the required-reason API entry for `NSUserDefaults` (used by `shared_preferences`): category `NSPrivacyAccessedAPICategoryUserDefaults`, reason `CA92.1`. Flutter plugins that ship their own manifests cover themselves.
- **Export compliance:** the LAN mode uses plain (unencrypted) WebSockets and the app uses no other encryption, so add `ITSAppUsesNonExemptEncryption = NO` to `Info.plist` and answer "No" to the encryption question.
- **Local network:** `NSLocalNetworkUsageDescription` and `NSBonjourServices` (`_carnet._tcp`) are already in `Info.plist`.

## 3. Google Play: content rating (IARC questionnaire)

Play Console > Policy > App content > Content rating. Category: **Game**.

| Section | Answer |
|---|---|
| Violence | No to all |
| Fear / horror | No |
| Sexuality / nudity | No to all |
| Language (profanity, crude humour) | No |
| Controlled substances (drugs, alcohol, tobacco) | No |
| **Gambling: does the app contain simulated gambling?** | **Yes** (slot machine with in-game currency that has no real value and cannot be bought) |
| Gambling: real money, or in-game currency that can be bought or exchanged for real value? | **No** |
| Does the app encourage or teach real gambling? | No |
| Miscellaneous: crude/discriminatory content | No |
| Users interact or exchange content (chat, UGC, sharing)? | **No**. The LAN mode syncs game state between devices in the same room; there is no chat, no free-text messaging, no public sharing. If a future version adds chat or nicknames visible beyond the local table, change this to Yes. |
| Shares the user's physical location with others | No |
| Allows purchase of digital goods | **Yes**: one non-consumable, Carnet Plus, which unlocks Mod Românesc. It never sells in-game money, chances or items for Păcănele. |
| Unrestricted internet access (web browser, search) | No |
| Is the app a web browser or search engine? | No |
| If the questionnaire asks about references to crime or illegal activity | **Yes, mild and satirical**: bribery and tax evasion presented as comedy with in-game consequences (fines, jail). No depiction of violence or drugs. |

**Expected ratings (IARC computes them):** PEGI 12 (simulated gambling), ESRB Teen (descriptor "Simulated Gambling"), USK 12, ClassInd 12/14, Google Play generic 12+. These are expectations, not guarantees; I could not run the IARC calculator.

## 4. Google Play: Data safety form

Play Console > Policy > App content > Data safety.

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| (Then the form skips the data-type, encryption and deletion questions.) | |
| Result on the listing | "No data collected" · "No data shared with third parties" |

Why this is accurate: Google counts data as "collected" when it is transmitted off the device to the developer or a third party. Carnet keeps game data in on-device storage; in LAN mode it is exchanged only among the players' own devices on their local network, in real time, and never reaches the developer or a server. The `INTERNET` permission is declared only because Android requires it for any socket, including local-network ones.

Other App content declarations:
| Declaration | Answer |
|---|---|
| Privacy policy | hosted `legal/privacy-policy.html` URL |
| Ads | **No, my app does not contain ads** |
| App access | **All functionality is available without special access** (no login) |
| Target audience and content | see section 5 |
| News app | No |
| COVID-19 contact tracing / status | No |
| Government app | No |
| **Financial features** | **My app doesn't provide any financial features.** (It looks like a bank but handles only play money for a board game. Say so if asked.) |
| Health apps | No health features |
| Gambling apps (real money) | Not applicable |

## 5. Target audience and families

**Recommendation: target audience 13–15, 16–17 and 18+. Do not select any age group under 13. Do not opt in to Google Play's "Designed for Families" / Teacher Approved, and do not use Apple's Kids category.**

Justification:
- **Simulated gambling.** Even with play money, a slot machine pushes the rating to 12+/13+ on both stores. Google's Families policy does not allow simulated gambling in apps aimed at children, and any age group under 13 would put the app under that policy.
- **Satirical themes.** Bribing tax inspectors, dodging taxes and loan sharks are jokes that land for teenagers and adults; they are not content a children's app should present as fun mechanics.
- **The people who hold the phone.** The app is run by the banker at a family game night. Younger kids play the board game, but they don't need the app on their own device.
- **"Appeals to children" question (Play):** answer **No**. The visual style is a bank passbook, there are no cartoon characters or child-oriented themes, and the store copy is written for adults.

Consequences of this choice: no Families policy obligations, no COPPA-specific requirements beyond what the privacy policy already states (nothing collected), and no need for an age gate since no data is collected and no real-money gambling exists.
