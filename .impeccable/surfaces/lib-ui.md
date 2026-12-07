---
version: 1
slug: "lib-ui"
primary_target: "lib/ui"
related_targets: []
---

# Surface: Table app (all screens)

Scope: the whole Flutter app (lib/ui). Mode: Operate. One shared device at a board-game table; banker in hand, phone-first, adapts to tablet/desktop with a two-pane layout.

Task: move money in one or two taps, see who leads, resolve Romanian Mode prompts, undo mistakes. States worth designing: active player, negative cash (in debt), bankrupt, mortgaged deed, dosar-blocked deed, pending prompts (tax, ANAF, dosar, macro), loan active, slot guardrail blocked, empty passbook, setup.

Constraints: Material 3 controls and navigation (bottom nav on compact, rail on expanded), 48dp targets, text scaling, EN/RO.

## Direction contract

THESIS: The bank is a CEC passbook: every money move prints as a dated, stamped line you can strike through. Refuses the category default of a grid of tinted player cards with a FAB.

OWN-WORLD: Bottle-green cover (#0F4D3A) owns the top bar and bottom nav; pale mint security paper (#E4EEE6) with a faint guilloché weave is the ground; ink #1A2420; violet teller-stamp ink (#5B3A8C) for confirmations and Romanian bureaucracy; storno red (#B3261E) for debt and undo. Archivo for UI with tabular figures; JetBrains Mono only for passbook lines. Rank by weight, case and reversal on a tight scale; only balances go big. Only the active player decodes to full colour.

STORY: The banker sees whose turn it is and their cash at a glance, fires the common move (rent, GO, buy, trade) in one tap, watches it print into the passbook with its proof ("2× set · base 18 = 36"), and strikes the last line with STORNO when someone shouts "undo".

FIRST VIEWPORT: Green cover bar (Round N, mode chip, undo). Active player block on paper: name, cash at 56pt, net worth, chips (deeds, ANAF risk, jail card). Four-up action row (Pay rent, + GO, Buy, Trade). Equal-scale table of other players (cash / worth). Last three passbook lines with stamps. Bottom nav: Table, Deeds, Trade, Passbook.

FORM: assigned direction, grounded candidate 6 of 7 (CEC passbook), seed:3d4b5e9ca7972913. Signature move: each new ledger line prints in and a rotated violet stamp lands on it; undo strikes the line in red with a STORNO stamp.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
