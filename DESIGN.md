---
name: Carnet
description: A table-side bank for physical Monopoly, kept as a CEC savings passbook.
colors:
  cover: "#0F4D3A"
  on-cover: "#F1F6F2"
  on-cover-muted: "#A9C7B6"
  paper: "#E4EEE6"
  paper-deep: "#D5E4D9"
  weave: "#0F4D3A14"
  ink: "#1A2420"
  ink-muted: "#4A5C54"
  rule: "#0F4D3A40"
  stamp: "#5B3A8C"
  storno: "#B3261E"
  credit: "#0F6B4C"
  on-cover-dark: "#E4EEE6"
  on-cover-muted-dark: "#8DB09D"
  paper-dark: "#13201B"
  paper-deep-dark: "#1B2B24"
  weave-dark: "#A9C7B60A"
  ink-dark: "#E4EEE6"
  ink-muted-dark: "#A3B8AD"
  rule-dark: "#A9C7B640"
  stamp-dark: "#B79BE3"
  storno-dark: "#F28B82"
  credit-dark: "#7FD3A8"
  on-credit-dark: "#06261C"
  group-brown: "#8A5530"
  group-light-blue: "#86C5E6"
  group-pink: "#CF4590"
  group-orange: "#EB8A1E"
  group-red: "#D3302B"
  group-yellow: "#F0CE22"
  group-green: "#1C9650"
  group-dark-blue: "#1F4C9A"
  group-railroad: "#2E3532"
  group-utility: "#8A918D"
  token-1: "#2F5FA8"
  token-2: "#C2407A"
  token-3: "#C98F12"
  token-4: "#5F8A3A"
  token-5: "#7A4A8C"
  token-6: "#D2642A"
  token-7: "#2B8C8C"
  token-8: "#8C5A3A"
typography:
  balance:
    fontFamily: "Archivo, sans-serif"
    fontSize: "60px"
    fontWeight: 800
    lineHeight: 1
    letterSpacing: "-1.5px"
    fontFeature: "tnum"
  balance-sheet:
    fontFamily: "Archivo, sans-serif"
    fontSize: "48px"
    fontWeight: 800
    lineHeight: 1.05
    fontFeature: "tnum"
  headline:
    fontFamily: "Archivo, sans-serif"
    fontSize: "26px"
    fontWeight: 800
    lineHeight: 1.1
    fontFeature: "tnum"
  title:
    fontFamily: "Archivo, sans-serif"
    fontSize: "22px"
    fontWeight: 800
    fontFeature: "tnum"
  title-bar:
    fontFamily: "Archivo, sans-serif"
    fontSize: "20px"
    fontWeight: 800
  row:
    fontFamily: "Archivo, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    fontFeature: "tnum"
  body:
    fontFamily: "Archivo, sans-serif"
    fontSize: "15.5px"
    fontWeight: 400
    lineHeight: 1.4
  body-sm:
    fontFamily: "Archivo, sans-serif"
    fontSize: "14.5px"
    fontWeight: 400
    lineHeight: 1.35
  button:
    fontFamily: "Archivo, sans-serif"
    fontSize: "15px"
    fontWeight: 700
  tile:
    fontFamily: "Archivo, sans-serif"
    fontSize: "13px"
    fontWeight: 700
  fact:
    fontFamily: "Archivo, sans-serif"
    fontSize: "13px"
    fontWeight: 600
    fontFeature: "tnum"
  nav:
    fontFamily: "Archivo, sans-serif"
    fontSize: "12.5px"
    fontWeight: 700
  label:
    fontFamily: "Archivo, sans-serif"
    fontSize: "11.5px"
    fontWeight: 700
    letterSpacing: "1.1px"
  ledger-title:
    fontFamily: "JetBrains Mono, monospace"
    fontSize: "13px"
    fontWeight: 600
    lineHeight: 1.35
  ledger-amount:
    fontFamily: "JetBrains Mono, monospace"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.35
  ledger-proof:
    fontFamily: "JetBrains Mono, monospace"
    fontSize: "11.5px"
    fontWeight: 400
    lineHeight: 1.35
rounded:
  swatch: "3px"
  stamp: "4px"
  band: "6px"
  control: "10px"
  option: "12px"
  dialog: "16px"
  sheet: "18px"
  pill: "999px"
spacing:
  gap: "8px"
  stack: "10px"
  block: "12px"
  section: "18px"
  gutter: "20px"
  page-end: "24px"
components:
  button-primary:
    backgroundColor: "{colors.cover}"
    textColor: "{colors.on-cover}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
    height: "52px"
  button-primary-dark:
    backgroundColor: "{colors.credit-dark}"
    textColor: "{colors.on-credit-dark}"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.cover}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
    height: "52px"
  button-end-turn:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.paper}"
    typography: "{typography.button}"
    rounded: "{rounded.control}"
    height: "52px"
  button-destructive:
    backgroundColor: "{colors.storno}"
    textColor: "#FFFFFF"
    rounded: "{rounded.control}"
  action-tile:
    backgroundColor: "{colors.cover}"
    textColor: "{colors.on-cover}"
    typography: "{typography.tile}"
    rounded: "{rounded.control}"
    height: "72px"
    padding: "10px 4px"
  action-tile-romanian:
    backgroundColor: "transparent"
    textColor: "{colors.stamp}"
    typography: "{typography.tile}"
    rounded: "{rounded.control}"
    height: "64px"
    padding: "8px 4px"
  fact-pill:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    typography: "{typography.fact}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  filter-chip:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    typography: "{typography.fact}"
    rounded: "{rounded.pill}"
  input:
    backgroundColor: "{colors.paper-deep}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
  app-bar:
    backgroundColor: "{colors.cover}"
    textColor: "{colors.on-cover}"
    typography: "{typography.title-bar}"
  nav-bar:
    backgroundColor: "{colors.cover}"
    textColor: "{colors.on-cover-muted}"
    typography: "{typography.nav}"
    height: "72px"
  nav-bar-selected:
    textColor: "{colors.on-cover}"
  sheet:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sheet}"
    padding: "0 20px 16px"
  dialog:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.dialog}"
  stamp:
    backgroundColor: "transparent"
    textColor: "{colors.stamp}"
    rounded: "{rounded.stamp}"
    padding: "2px 6px"
  passbook-line:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    typography: "{typography.ledger-title}"
    height: "52px"
    padding: "9px 0"
  deed-band:
    textColor: "#FFFFFF"
    typography: "{typography.label}"
    rounded: "{rounded.band}"
    padding: "7px 12px"
  deed-row:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    height: "56px"
    padding: "8px 12px"
  deed-row-mortgaged:
    backgroundColor: "{colors.paper-deep}"
---

# Design System: Carnet

## Overview

**Creative North Star: "The CEC Passbook"**

Carnet is a savings-bank passbook that a banker holds at the game table. The bottle-green cloth cover frames every screen: the top bar and the bottom navigation (or rail on wide screens) are the cover, and everything between them is pale mint security paper with a faint guilloché weave. Every money move prints as a dated line in typewriter mono, gets a rotated violet teller stamp, and can be struck through in red with STORNO. The app refuses the usual grid of tinted player cards with a floating action button. The passbook's ruled columns, stamps and strike-throughs carry the structure.

Density is that of a bank ledger read at arm's length. Type sizes stay on a tight scale and rank comes from weight, case and colour. The active player's cash is the only big number on the table screen. Everyone else sits in one ruled table at the same size. Colour is scarce: green for the bank's own controls, violet for stamps and Romanian bureaucracy, red for debt and reversal. Only the active player's token is filled; the others are outlined.

It is a Material 3 app on every target (Android, iOS, web, desktop). Material supplies the controls, sheets, dialogs and navigation, and the passbook world is set through the theme rather than built as custom widgets. Light and dark themes both ship. The cover green stays the same in both, and the paper turns to deep green-black.

**Key Characteristics:**
- A green cover frames mint security paper with a guilloché weave
- Money moves print as mono passbook lines with a rotated rubber stamp
- Undo strikes the line in storno red and stamps it STORNO
- Rank comes from weight, uppercase and colour, not size; only balances go big
- Only the active player decodes to full colour
- Ruled hairlines and 2px green rules structure the page instead of cards

## Colors

A three-ink passbook: cover green, teller violet and storno red on mint paper, each with one job.

### Primary
- **Bottle-Green Cover** (`cover`): the top bar, navigation bar and rail, filled buttons, the four-up action tiles, 2px section rules and the focused input border. In dark mode it stays as the chrome, but filled buttons and `primary` switch to **Mint Credit** (`credit-dark`) so they stay legible on dark paper.

### Secondary
- **Teller-Stamp Violet** (`stamp`): rubber stamps on passbook lines and prompt dialogs, Romanian Mode action tiles, ANAF risk and hidden-money facts, and text selection (at 25% alpha). It marks bureaucracy and confirmation, never navigation.

### Tertiary
- **Storno Red** (`storno`): negative cash, the in-debt hint, jail, loans, macro events, mortgaged or blocked deed status, strike-through lines on undone entries and the STORNO stamp, and the destructive New game button.
- **Credit Green** (`credit`): the amount on money-in passbook lines (shown with a `+`). Only used on amounts.

### Neutral
- **Security Paper** (`paper`): the scaffold, sheets and dialogs.
- **Deep Paper** (`paper-deep`): input fills, mortgaged deed rows and every Material surface container.
- **Guilloché Weave** (`weave`, 8% cover): the 0.5px banknote line work painted under all paper.
- **Ledger Ink** (`ink`): body and figures; also the End turn button fill and the snackbar.
- **Faded Ink** (`ink-muted`): labels, proofs, net-worth column, unowned deeds.
- **Ruling** (`rule`, 25% cover): hairline row rules, outlines, chip borders and the drag handle.
- **Cover Text** (`on-cover`, `on-cover-muted`): selected and unselected states on the cover.

### Board and player colours
The colour-group colours (`group-*`) and the eight player token colours (`token-*`, after the polymer leu notes) are game data, not brand. A group swatch always appears with the group's name, and a token dot always appears with the player's name.

### Named Rules
**The Three Inks Rule.** Green belongs to the bank's controls, violet to stamps and Romanian bureaucracy, red to debt and reversal. A colour never takes on another's job.

**The Decode Rule.** Only the active player's token is filled. Other players get an outlined token and stay at the same scale as each other.

**The Band Contrast Rule.** Text on a colour-group band uses white when white reaches a WCAG contrast ratio of 4.5:1 or more against the band, and ledger ink otherwise. Pick the colour by computing the ratio, never by eye.

## Typography

**UI Font:** Archivo (variable; the `wght` axis is set to match the weight), with tabular figures always on
**Ledger Font:** JetBrains Mono, only inside passbook lines

**Character:** Archivo is a grotesque with a heavy 800 weight that suits bank headings and wide-set uppercase labels. JetBrains Mono is the passbook's printer: it sets the round number, description, proof and amount of each printed line, and is used nowhere else.

### Hierarchy
- **Balance** (800, 60px, 1.0, -1.5px tracking): the active player's cash. Scales down to fit, never wraps. One per screen.
- **Balance, sheet** (800, 48px, 1.05): the high bid in an auction. The slot bet uses 44px and a jackpot result 34px.
- **Headline** (800, 26px, 1.1): prompt dialog titles and amount input fields.
- **Title** (800, 22px): sheet titles; 21px for the "Ana's turn" line and dialog titles; 20px for the cover bar's round counter.
- **Row** (600–700, 16px): player names and cash in the table; deed rent at 800.
- **Body** (400, 15.5px, 1.4): dialog content. **Body small** (400, 14.5px, 1.35): sheet subtitles.
- **Button** (700, 15px). **Tile** (700, 13px): labels under icons in action tiles.
- **Fact** (600, 13px): pills and chips.
- **Label** (700, 11.5px, 1.1px tracking, uppercase): column headers, section rules, field captions such as CASH, and deed bands.
- **Ledger** (JetBrains Mono, line height 1.35): title 13/600, amount 14/600, round 12/400, proof 11.5/400.

### Named Rules
**The Only Balances Go Big Rule.** Nothing but a money figure (cash, a bid, a bet or a slot result) goes above 26px. Hierarchy below that comes from weight (400–800), uppercase labels and ink versus faded ink.

**The Printer Rule.** Mono is only for what the passbook prints. UI copy, buttons, deed prices and table figures stay in Archivo with tabular figures.

## Layout

All screens share a 20px side gutter. Elements in a row sit 8px apart. Vertical rhythm steps by 10, 12, 18 and 22px between blocks, and scrolling pages end with 24px of padding. Interactive rows are at least 52px tall (deed rows 56px), buttons are 52px, action tiles 72px and Romanian tiles 64px, so every target is at least 48dp.

The table screen reads top to bottom: active-player block, a four-up action row with More and End turn below it, an optional Romanian section, the other players in a ruled Player/Cash/Worth table with fixed 92px figure columns, then the last three passbook lines.

Responsive behaviour follows Material width classes. Below 600px a bottom navigation bar is used; from 600px it becomes a navigation rail (88px wide, labels always shown). From 680px the table screen splits in two: the table column takes 55% of the width (clamped to 380–600px) and the embedded passbook fills the rest, separated by a vertical rule. Deeds flow in 1, 2 or 3 columns at 700px and 1100px, with a 24px gap. Sheets are capped at 640px wide.

## Elevation & Depth

The passbook is flat. Bars, navigation and buttons have zero elevation, and nothing scrolls under a tint. Depth comes from ink: the paper changes tone (paper to deep paper), hairline rules separate rows and 2px cover-green rules close off sections. The only shadows are the Material defaults under modal sheets and dialogs. Their surface tint is turned off, so they stay plain paper.

### Named Rules
**The Ruled Not Raised Rule.** Group content with rules and tone changes. A row, block or table never becomes an elevated card.

## Shapes

Corners are slight and functional. Buttons, inputs, snackbars and action tiles use a 10px radius. Option cards use 12px, dialogs 16px and bottom sheets 18px on the top corners. Deed group bands have 6px top corners and flow straight into their ruled rows. Stamps use a 4px corner and are drawn rotated (−0.14 rad on lines, +0.22 rad on prompts) with a 1.8px border. Facts and chips are full pills. Token dots are circles with a 2px ring, filled only for the active player. Group swatches are 3px-rounded squares with a 25% ink border.

## Components

### Buttons
- **Shape:** gently rounded (10px), 52px tall, labels in Archivo 700 at 15px.
- **Primary (filled):** cover green with cover text in light mode; mint credit with dark green text in dark mode.
- **Outlined:** a 1.5px cover-green border with green text (on-cover-muted border and ink text in dark mode). Used for the second tier of actions.
- **End turn:** filled in ledger ink with paper text. It names the next player ("Pass to Bogdan").
- **Destructive:** storno fill with white text, used only to confirm New game.
- **Text:** primary colour, at least 48px, used for "See all" and dialog cancel.

### Action Tiles (signature)
An icon above a two-line label in a square-ish tile, four in a row. Pay rent and Pass GO are filled green; Buy and Trade are outlined. The Romanian Mode row (Cămătar, Ciordeală, Păcănele) uses violet outlined tiles. A blocked tile has a rule-coloured border and explains why in a tooltip.

### Facts and Chips
- **Fact pill:** a 1.4px outlined pill with 13px/600 text and an optional 15px icon. The border and text take the meaning colour: rule and ink when neutral, violet for ANAF, red for debt, jail or a macro event.
- **Filter chip:** a transparent pill with a 1.2px rule border. Selected chips get a 14% cover tint and no checkmark.

### Inputs
- **Style:** filled with deep paper, a 1px rule outline and 10px radius. Labels are 14px/600 in faded ink. Amount fields type at 26px/800.
- **Focus:** the border switches to primary at 2px.

### Navigation
- **Cover bar:** cover green with no elevation. Shows "Round N" at 20/800, a mode badge (11px/800 uppercase, 5px radius: filled on-cover for Romanian, outlined for Vanilla), undo, an EN/RO switch and an overflow menu. Undo greys out to 50% on-cover-muted when nothing can be undone.
- **Bottom bar / rail:** cover green, 72px tall. The selected item is on-cover with a 16% on-cover indicator; unselected items are on-cover-muted. Tabs are Table, Deeds, Trade and Passbook.

### Sheets and Dialogs
- **Sheet:** security paper with 18px top corners and a rule-coloured drag handle. It contains a title (22/800), an optional subtitle, scrolling content and actions pinned at the bottom and stacked 10px apart.
- **Prompt dialog:** paper, 16px radius, title at 26/800. A 15px stamp is struck across the title's top-right corner: violet for bureaucracy, red for an ANAF audit.

### Passbook Line (signature)
A ruled mono row at least 52px tall. Columns: the round number (34px wide), the title with an optional proof line underneath ("2× set · base 18 = 36"), and a right-aligned 92px column for the amount with the stamp below it. Amounts are signed: `+` in credit green, `−` in ink, or faded ink when no money moved. A new line prints in over 520ms: its height and opacity grow over the first 45% of the time (ease-out cubic), then the stamp drops in from 1.6× scale (ease-out back). A struck line is drawn through in red at 2px thickness and carries a red STORNO stamp. With reduced motion, lines appear already printed. Stamp words are Romanian bank terms in both locales: PLĂTIT, ÎNCASAT, ANAF, STORNO, SECHESTRU, DOSAR.

### Deed Groups
Each colour group starts with a full-colour band holding its uppercase name, followed by ruled deed rows. Owned deeds show the name at 700 weight, the owner's token, a status line and the current rent at 800. Unowned deeds show in faded ink at 500 with their price. Mortgaged rows are filled with deep paper and show "—" for rent.

## Do's and Don'ts

### Do:
- **Do** print every money move as a passbook line with a proof when the amount was calculated, and stamp it.
- **Do** keep the cover green on the top bar and navigation, and keep content on guilloché paper.
- **Do** rank by weight (400–800), uppercase 11.5px labels and ink versus faded ink before reaching for size.
- **Do** keep figures in Archivo with tabular figures on, right-aligned in fixed-width columns.
- **Do** show undo as a strike-through and a STORNO stamp in storno red.
- **Do** choose text colour on group bands by WCAG ratio (≥ 4.5:1 for white, otherwise ink).
- **Do** keep every interactive target at least 48dp and rows at least 52px.

### Don't:
- **Don't** lay players out as a grid of tinted cards or add a floating action button.
- **Don't** set anything but money figures (cash, bids, bets, slot results) above 26px.
- **Don't** use JetBrains Mono outside passbook lines.
- **Don't** use violet for navigation or primary actions, or red for anything but debt, danger or reversal.
- **Don't** fill a non-active player's token or give that player a larger size.
- **Don't** raise rows or blocks into elevated cards. Use rules and paper tone instead.
- **Don't** show a group colour or token colour without the group's or player's name.
