# Carnet Privacy Policy

**Effective date:** 8 December 2026
**App:** Carnet: Board Game Banker (iOS, Android, and the web and desktop builds)
**Developer:** Stefan Feher ("I", "me")
**Contact:** stefanflorinf@gmail.com

## The short version

Carnet does not collect, upload, share or sell any personal data. There are no accounts, no ads, no analytics and no tracking. Your games are saved only on your own device. The optional "Play together" mode connects phones on the same Wi-Fi directly to each other, and that data never leaves your local network.

## 1. What the app stores, and where

When you play, Carnet saves the game you set up so it survives closing the app:

- the player names you type, balances, deeds, loans and every passbook line;
- your game settings (mode, house rules, starting cash) and the app language.

This data is stored **only in the app's local storage on your device** (on the web build: your browser's local storage). It is not sent to me or to anyone else. It stays there until you start a new game, clear the app's data, or uninstall the app. Player names do not have to be real names; nicknames work just as well.

## 2. What I collect

Nothing. Carnet has:

- no accounts or sign-in;
- no analytics, crash reporting, advertising or attribution SDKs, and no other third-party SDKs that collect data;
- no advertising identifiers, device identifiers, location, contacts, photos, microphone or camera access;
- no servers. I do not operate any backend for Carnet.

## 3. Network use

**Playing on one device:** Carnet makes no network connections at all.

**Optional "Play together" over local Wi-Fi:** if you choose to open a table (host) or join one, devices on the **same local network** talk directly to each other:

- The host phone announces its table on the local network (Bonjour / mDNS service `_carnet._tcp`) and listens for connections on its local IP address. Joining phones find it nearby or connect with the host's address and a 4-digit room code.
- What is exchanged: the current game state (player names, balances, deeds, passbook lines) and the moves players make.
- In Mod Românesc, a player's hidden figures (such as hidden cash and ANAF risk) are not shown on other players' phones; the host phone keeps the bank.
- It is never sent over the internet and never to a server run by me or anyone else. It stops when the host closes the table or the app.
- Local traffic is not end-to-end encrypted. Use Play together on networks you trust, such as your home Wi-Fi, rather than public hotspots. Anyone who joins your table sees the shared game, so only share the room code with the people at your table.

**Permissions this needs.** On iOS, the system asks for **Local Network** permission the first time you host or join; you can refuse or later turn it off in Settings > Privacy & Security > Local Network. Carnet still works on a single device without it. On Android, the app declares network permissions (`INTERNET`, needed for any socket including local ones; `ACCESS_NETWORK_STATE`; `CHANGE_WIFI_MULTICAST_STATE`, needed to discover tables). None of these give me access to anything.

## 4. Sharing and selling

I do not share, sell, rent or trade any data, because I do not have any.

## 5. App stores and hosting

Apple (App Store) and Google (Google Play) process data under their own privacy policies when you browse, download or update apps. If you have opted in to share diagnostics with app developers in your device settings, Apple or Google may show me aggregated, anonymous crash and usage statistics in their developer consoles. Carnet adds nothing to that.

If you buy Carnet Plus, the purchase is handled entirely by Apple or Google: your payment details and store account never reach Carnet or me. The store only tells the app that Carnet Plus is owned, and the app keeps that one fact in its local storage on your device, next to a note of whether the free Mod Românesc game has been played. Neither is sent anywhere. On Android, Carnet asks Google Play at start-up whether Plus was bought before, so a reinstall unlocks by itself.

If you use a web build, the website that serves it may keep standard server logs under its host's own policy.

## 6. Children's privacy

Carnet is not directed at children under 13; its store age rating is 13+ because Mod Românesc includes a simulated slot machine played with in-game money and satire about bribes and tax evasion. Carnet collects no personal information from anyone, including children. If you are a parent or guardian and have a question, write to the contact address below.

## 7. Your rights

Under the GDPR and similar laws you have rights to access, correct, delete and port your personal data and to object to processing. Because I hold no data about you, there is nothing for me to access or delete on my side. You fully control the data on your device: start a new game, clear the app's storage, or uninstall Carnet to delete it. If you are in the EU you can also lodge a complaint with your data protection authority (in Romania, ANSPDCP, www.dataprotection.ro).

## 8. Changes to this policy

If Carnet ever starts handling data differently, I will update this policy, change the effective date above and describe the change in the app's release notes before the change ships.

## 9. Contact and support {#support}

Questions about privacy, bugs or help with the app: **Stefan Feher, stefanflorinf@gmail.com**. I read every message.
