// Single source of truth for the voiceover lines (per beat) and on-screen copy.
// SCRIPT.md mirrors this file; scripts/generate-voiceover.ts reads VO from here.
// House rule: never name the board game brand. "Board game night" only.

export type Lang = "en" | "ro";

export const BEAT_ORDER = [
  "hook",
  "vanilla",
  "passbook",
  "calm",
  "switch",
  "anaf",
  "spaga",
  "camatari",
  "pacanele",
  "payoff",
  "end",
] as const;

export type BeatId = (typeof BEAT_ORDER)[number];

export const VO: Record<Lang, Record<BeatId, string>> = {
  en: {
    hook: "Board game night. One phone is the bank.",
    vanilla:
      "Carnet replaces the paper money and does the math. Rent, colour sets, houses, mortgages, trades, auctions.",
    passbook: "Every move lands in the passbook, and Undo is exact.",
    calm: "That's Vanilla. Calm. Correct.",
    switch: "Now flip the switch. Romanian Mode!",
    anaf: "Dodge the rent tax... until ANAF knocks.",
    spaga: "Offer a bribe? Fifty-fifty.",
    camatari: "Borrow from the loan sharks at fifteen percent a round.",
    pacanele: "Pull the slots. Pick a pocket.",
    payoff: "Chaos at the table. Exact math in the bank.",
    end: "Carnet. Your board game banker. In English and Romanian.",
  },
  ro: {
    hook: "Seară de joc. Un singur telefon e banca.",
    vanilla:
      "Carnet înlocuiește banii de hârtie și face calculele. Chirii, seturi de culori, case, ipoteci, schimburi, licitații.",
    passbook: "Fiecare mișcare intră în carnet, iar orice greșeală se anulează exact.",
    calm: "Ăsta e modul Vanilla. Calm. Corect.",
    switch: "Acum apasă butonul. Mod Românesc!",
    anaf: "Ascunzi impozitul pe chirie... până bate ANAF-ul la ușă.",
    spaga: "Dai șpagă? Cincizeci la sută șanse.",
    camatari: "Te împrumuți la cămătari, cu cincisprezece la sută pe rundă.",
    pacanele: "Joci la păcănele. Mai ciordești ceva.",
    payoff: "Haos la masă. Matematică exactă în bancă.",
    end: "Carnet. Bancherul de joc. În română și engleză.",
  },
};

/** Full voiceover text, beats joined by single spaces (char offsets matter). */
export const voText = (lang: Lang): string => BEAT_ORDER.map((b) => VO[lang][b]).join(" ");

/** Char range of every beat inside voText(lang). */
export const beatCharRanges = (lang: Lang): Record<BeatId, { start: number; end: number }> => {
  const out = {} as Record<BeatId, { start: number; end: number }>;
  let cursor = 0;
  for (const b of BEAT_ORDER) {
    const len = VO[lang][b].length;
    out[b] = { start: cursor, end: cursor + len };
    cursor += len + 1;
  }
  return out;
};

// ------------------------------------------------------------ on-screen copy

export type Copy = {
  hookA: string;
  hookB: string;
  coverSub: string;
  features: { label: string; detail: string }[];
  passbookTitle: string;
  undoExact: string;
  vanillaWord: string;
  calmCorrect: [string, string];
  flip: string;
  modeName: string;
  knock: string;
  anafLine: string;
  anafFine: string;
  spagaTitle: string;
  spagaOdds: string;
  spagaFail: string;
  camatarTitle: string;
  camatarRate: string;
  camatarSeize: string;
  slotsTitle: string;
  slotsOdds: [string, string, string];
  ciordTitle: string;
  ciordLine: string;
  chaos: string;
  exact: string;
  appName: string;
  tagline: string;
  langs: string;
  disclaimer: string;
  lan: string;
  vanillaTag: string;
  roTag: string;
};

export const COPY: Record<Lang, Copy> = {
  en: {
    hookA: "Board game night.",
    hookB: "One phone is the bank.",
    coverSub: "BOARD GAME BANKER",
    features: [
      { label: "Rent", detail: "auto-calculated" },
      { label: "Colour sets", detail: "2× rent" },
      { label: "Houses · Hotel", detail: "built in" },
      { label: "Mortgages", detail: "10% interest" },
      { label: "Trades", detail: "cash + deeds, one swap" },
      { label: "Auctions", detail: "10-second clock" },
    ],
    passbookTitle: "PASSBOOK",
    undoExact: "Undo is exact.",
    vanillaWord: "VANILLA",
    calmCorrect: ["Calm.", "Correct."],
    flip: "Flip the switch",
    modeName: "MOD ROMÂNESC",
    knock: "KNOCK KNOCK",
    anafLine: "Dodged the rent tax?",
    anafFine: "Fine = hidden × 2 + 100",
    spagaTitle: "Șpagă?",
    spagaOdds: "35% of the fine · 50% odds",
    spagaFail: "Fail = pay both + jail",
    camatarTitle: "Cămătari",
    camatarRate: "15% per round",
    camatarSeize: "Miss twice: they take your cheapest street",
    slotsTitle: "Păcănele",
    slotsOdds: ["57% lose", "40% 2×", "3% jackpot 4×"],
    ciordTitle: "Ciordeală",
    ciordLine: "45% chance to lift 12% of their cash",
    chaos: "Chaos at the table.",
    exact: "Exact math in the bank.",
    appName: "Carnet",
    tagline: "Board Game Banker",
    langs: "English · Română",
    disclaimer: "No real money involved. Ever.",
    lan: "Host a table over Wi-Fi. Friends join from their own phones.",
    vanillaTag: "VANILLA",
    roTag: "ROMANIAN MODE",
  },
  ro: {
    hookA: "Seară de joc.",
    hookB: "Un singur telefon e banca.",
    coverSub: "BANCHERUL DE JOC",
    features: [
      { label: "Chirii", detail: "calculate automat" },
      { label: "Seturi de culori", detail: "chirie dublă" },
      { label: "Case · Hotel", detail: "incluse" },
      { label: "Ipoteci", detail: "dobândă 10%" },
      { label: "Schimburi", detail: "bani + titluri, dintr-o mișcare" },
      { label: "Licitații", detail: "ceas de 10 secunde" },
    ],
    passbookTitle: "CARNET",
    undoExact: "Anulare exactă.",
    vanillaWord: "VANILLA",
    calmCorrect: ["Calm.", "Corect."],
    flip: "Apasă butonul",
    modeName: "MOD ROMÂNESC",
    knock: "CIOC CIOC",
    anafLine: "Ai ascuns impozitul?",
    anafFine: "Amendă = ascuns × 2 + 100",
    spagaTitle: "Șpagă?",
    spagaOdds: "35% din amendă · 50% șanse",
    spagaFail: "Pică = plătești tot + pușcărie",
    camatarTitle: "Cămătari",
    camatarRate: "15% pe rundă",
    camatarSeize: "Două rate ratate: îți iau cea mai ieftină stradă",
    slotsTitle: "Păcănele",
    slotsOdds: ["57% pierzi", "40% 2×", "3% jackpot 4×"],
    ciordTitle: "Ciordeală",
    ciordLine: "45% șanse să șterpelești 12% din bani",
    chaos: "Haos la masă.",
    exact: "Matematică exactă în bancă.",
    appName: "Carnet",
    tagline: "Bancherul de joc",
    langs: "Română · English",
    disclaimer: "Fără bani reali. Niciodată.",
    lan: "Masă pe Wi-Fi: prietenii intră de pe telefoanele lor.",
    vanillaTag: "VANILLA",
    roTag: "MOD ROMÂNESC",
  },
};
