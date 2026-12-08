# Carnet

A cross-platform Flutter companion for property-trading board games like the classic one you already own. One shared device is the bank: it replaces paper money, calculates rent, logs every movement with its math, and undoes mistakes. It has two modes:

- **Vanilla:** standard rules plus common house rules.
- **Mod Românesc:** a satirical Romanian economy layered on top, with rent tax you can dodge, ANAF audits, șpagă, cămătari, player loans, ciordeală, păcănele, dosar cu șină and ROBOR macro events.

English and Romanian ship first. Adding a language means adding one ARB file.

## Run

```bash
flutter pub get
flutter run            # any connected device, or -d chrome / -d macos
flutter test           # engine math + widget tests
```

## Architecture

```
lib/
  main.dart                 loads the board asset + prefs, starts ProviderScope
  app.dart                  MaterialApp, themes, localisation, Setup ↔ Shell
  domain/                   pure Dart, no Flutter imports
    models/                 immutable values with copyWith + JSON
      board.dart            PropertyDef, ColorGroup, Board (static deed data)
      game_state.dart       GameState: the whole game as one value
      player.dart           Player + RomanianStats (auditRisk, evadedTotal, ...)
      deed.dart             ownership, houses (5 = hotel), mortgage, dosar block
      loan.dart             cămătar and player-to-player loans
      ledger_entry.dart     Transaction log entries (data, localised in the UI)
      macro_event.dart      ROBOR / IRCC events
      prompt.dart           decisions the engine waits on (tax, ANAF, dosar)
      game_settings.dart    mode, house rules, starting cash, GO salary
      trade_offer.dart      both sides of an atomic trade
    engine/
      game_engine.dart      Vanilla rules: GameState -> GameState, or throws
      rule_layer.dart       hooks a mode layers on (rent, purchase, turn, round)
      romanian_rules.dart   Romanian Mode = one RuleLayer + its own actions
      economy.dart          rent, net worth, macro-adjusted prices
      rule_error.dart       guardrails as typed errors (localised in the UI)
      random_source.dart    injectable dice; tests script every roll
  data/                     board asset loader, local persistence
  domain/commands/          GameCommand: every action as serializable data
  state/
    game_controller.dart    Riverpod: session, undo stack, locale
    backends.dart           Local / Host / Client game backends
  net/                      LAN play: protocol v1, WebSocket host + client,
                            Bonjour discovery (_carnet._tcp), redaction
  l10n/                     app_en.arb, app_ro.arb (+ generated code)
  ui/
    theme/                  CEC passbook theme (light + dark)
    screens/                setup, shell, table, deeds, trade, passbook
    sheets/                 rent, buy + auction, player moves, deed,
                            Romanian sheets, prompt dialogs
    widgets/                paper ground, stamps, passbook line
assets/boards/classic.json  the board's deeds (ids, prices, rents)
assets/boards/carnet-names.json  Carnet's own street names (the default;
                            classic names are a device setting)
```

**How state flows.** Every action is a pure engine transition `GameState → GameState`. `GameController.apply` runs it, pushes the previous state onto the undo stack, and saves the result. Undo pops a snapshot, so it is exact by construction: money, deeds, loans, hidden ANAF state and pending prompts all roll back together. A rule violation throws a `RuleException`, and the UI shows it as a localised message with nothing changed.

**Play together over Wi-Fi.** One phone hosts (`HostBackend`), the rest join (`ClientBackend`) by Bonjour discovery or by typing the host's address and 4-digit room code. Only the host runs the engine. Phones send `GameCommand`s, and the host applies them through the same undo-and-save path, then broadcasts the state. Each phone gets a redacted state: other players' ANAF risk, hidden money and bribes stay secret. Romanian Mode decisions pop up on the phone seated as that player. Undo is host-only. Single-device play (`LocalBackend`) stays the default.

**Modes as layers.** `GameEngine` fires hooks at fixed points (rent collected, property acquired, hotel built, turn start, round end). `RomanianRules` is a `RuleLayer` that reacts to them by charging loan interest, raising tax prompts, running audits and starting macro events. Vanilla never learns that ANAF exists, and a new mode is another layer.

**Decisions live in state.** When Romanian Mode needs a choice (declare or evade, pay the fine or bribe, pay the stamp or wait), the engine enqueues a `Prompt` in `GameState`. The shell shows it as a dialog. Because the prompt is part of the state, it survives restarts and undo.

## Carnet Plus

Vanilla Mode is free. Mod Românesc is free for one game per device, then unlocked by **Carnet Plus**, a one-time in-app purchase (`carnet_plus`). Only the device that starts a game needs it; phones that join over Wi-Fi play the host's mode.

- `lib/data/billing.dart`: the store behind a small `Billing` interface (`in_app_purchase` on Android, iOS and macOS; nothing to sell on web and desktop, where Plus counts as owned).
- `lib/state/plus.dart`: ownership, the free game, buy and restore. `GameController.start` refuses a Mod Românesc game once neither is left.
- `lib/ui/sheets/plus_sheet.dart`: the purchase sheet. `--dart-define=CARNET_DEMO_STORE=true` swaps in a pretend store for captures.
- Store setup: `store-launch/iap/README.md`.

## Rules implemented

Vanilla: starting cash and GO salary, liquid cash vs net worth, auto-rent (2× full set, houses and hotel, railroads 25/50/100/200, utilities 4×/10× dice), even building, selling buildings at half price, mortgage and 10% unmortgage interest (mortgaged deeds collect nothing), atomic trades (cash, deeds, jail cards), a quick auction with a resetting 10-second clock, Free Parking pot, double GO on an exact landing, no rent in jail, and bankruptcy to a creditor or to the bank.

Romanian Mode follows the spec exactly, and `test/romanian_engine_test.dart` pins each number. Where the spec left something open, these are the choices made:

- Inflation's +20% also applies to the ANAF fine, the rent tax, the jail fine and the dosar stamp (all are bank fines or taxes).
- A cămătar's second missed payment seizes the deed and resets the miss counter. Interest isn't added on that miss. If no unmortgaged deed is left, the interest compounds instead.
- Black Friday applies to direct purchases, not auctions. A dosar can trigger on both.
- Forced payments (rent, fines, interest) may push cash negative. The player then mortgages, sells or declares bankruptcy. Voluntary spending needs the cash up front.

## License

MIT. Fonts: Archivo and JetBrains Mono, SIL Open Font License (`assets/fonts/OFL-*.txt`).
