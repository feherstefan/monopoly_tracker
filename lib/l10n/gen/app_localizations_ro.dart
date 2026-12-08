// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'Carnet';

  @override
  String get navTable => 'Masa';

  @override
  String get navDeeds => 'Titluri';

  @override
  String get navTrade => 'Schimb';

  @override
  String get navPassbook => 'Carnet';

  @override
  String roundN(int n) {
    return 'Runda $n';
  }

  @override
  String get modeVanilla => 'Clasic';

  @override
  String get modeRomanian => 'Mod Românesc';

  @override
  String get undo => 'Anulează';

  @override
  String get undoLast => 'Anulează ultima linie';

  @override
  String get nothingToUndo => 'Nimic de anulat';

  @override
  String get cash => 'Numerar';

  @override
  String get netWorth => 'Avere netă';

  @override
  String get worth => 'Avere';

  @override
  String get player => 'Jucător';

  @override
  String turnOf(Object name) {
    return 'Rândul lui $name';
  }

  @override
  String endTurnTo(Object name) {
    return 'Predă lui $name';
  }

  @override
  String get actionRent => 'Plătește chirie';

  @override
  String get actionGo => 'Trece de START';

  @override
  String get actionBuy => 'Cumpără';

  @override
  String get actionTrade => 'Schimb';

  @override
  String get actionMore => 'Mai mult';

  @override
  String deedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de titluri',
      few: '$count titluri',
      one: '1 titlu',
      zero: 'Niciun titlu',
    );
    return '$_temp0';
  }

  @override
  String jailCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de carduri de ieșire',
      few: '$count carduri de ieșire',
      one: '1 card de ieșire',
    );
    return '$_temp0';
  }

  @override
  String get inJail => 'La pârnaie';

  @override
  String get inDebt => 'Pe minus';

  @override
  String get inDebtHint => 'Ipotechează, vinde clădiri sau declară faliment.';

  @override
  String get bankrupt => 'Faliment';

  @override
  String auditRisk(Object pct) {
    return 'Risc ANAF $pct%';
  }

  @override
  String evadedAmount(Object amount) {
    return 'Ascuns $amount';
  }

  @override
  String pot(Object amount) {
    return 'Pușculiță $amount';
  }

  @override
  String macroActive(Object event, int round) {
    return '$event până în runda $round';
  }

  @override
  String get emptyPassbook =>
      'Încă nimic tipărit. Fiecare plată ajunge aici, cu socoteala ei.';

  @override
  String get recentLines => 'Ultimele în carnet';

  @override
  String get seeAll => 'Deschide carnetul';

  @override
  String get setupTitle => 'Joc nou';

  @override
  String get setupPlayers => 'Jucători';

  @override
  String get addPlayer => 'Adaugă jucător';

  @override
  String playerNameHint(int n) {
    return 'Jucătorul $n';
  }

  @override
  String get removePlayer => 'Scoate';

  @override
  String get startingCash => 'Bani de start';

  @override
  String get goSalary => 'Salariu la START';

  @override
  String get gameMode => 'Mod de joc';

  @override
  String get modeVanillaDesc => 'Reguli standard. O bancă rapidă și cinstită.';

  @override
  String get modeRomanianDesc =>
      'Impozit pe care-l poți ocoli, controale ANAF, șpagă, cămătari, păcănele. Contabilul a părăsit grupul.';

  @override
  String get houseRules => 'Reguli de casă';

  @override
  String get ruleFreeParking => 'Pușculița de la Parcare';

  @override
  String get ruleFreeParkingDesc =>
      'Amenzile și taxele se strâng într-un jackpot.';

  @override
  String get ruleDoubleGo => 'Dublu la START exact';

  @override
  String get ruleDoubleGoDesc =>
      'Dacă oprești fix pe START, primești de două ori.';

  @override
  String get ruleNoRentJail => 'Fără chirie din pârnaie';

  @override
  String get ruleNoRentJailDesc => 'Proprietarul închis nu încasează nimic.';

  @override
  String get startGame => 'Deschide carnetul';

  @override
  String get needTwoPlayers => 'Adaugă cel puțin doi jucători.';

  @override
  String get continueGame => 'Continuă jocul';

  @override
  String get newGame => 'Joc nou';

  @override
  String get newGameConfirm =>
      'Închizi carnetul ăsta definitiv și o iei de la capăt?';

  @override
  String get cancel => 'Renunță';

  @override
  String get confirm => 'Confirmă';

  @override
  String get done => 'Gata';

  @override
  String get language => 'Limba';

  @override
  String get settings => 'Meniul jocului';

  @override
  String get payRentTitle => 'Cine unde a oprit?';

  @override
  String get payer => 'Plătitor';

  @override
  String get property => 'Proprietate';

  @override
  String get diceTotal => 'Suma zarurilor';

  @override
  String payAmount(Object amount) {
    return 'Plătește $amount';
  }

  @override
  String get pickDeed => 'Alege un titlu';

  @override
  String get noRentableDeeds => 'Încă nu deține nimeni nimic.';

  @override
  String get buyTitle => 'Cumpără un titlu';

  @override
  String buyFor(Object amount) {
    return 'Cumpără · $amount';
  }

  @override
  String get auction => 'Licitație';

  @override
  String auctionTitle(Object property) {
    return 'Licitație · $property';
  }

  @override
  String get highBid => 'Cea mai mare ofertă';

  @override
  String get noBids => 'Nicio ofertă încă';

  @override
  String sellTo(Object name, Object amount) {
    return 'Vândut lui $name · $amount';
  }

  @override
  String timeLeft(int s) {
    return '${s}s';
  }

  @override
  String get allSold => 'Toate titlurile au proprietar.';

  @override
  String get moreTitle => 'Alte mutări';

  @override
  String get payTax => 'Plătește taxă sau amendă';

  @override
  String get incomeTax => 'Impozit pe venit';

  @override
  String get luxuryTax => 'Taxă de lux';

  @override
  String get otherAmount => 'Altă sumă';

  @override
  String get receiveBank => 'Încasează de la bancă';

  @override
  String get payPlayer => 'Plătește alt jucător';

  @override
  String claimPot(Object amount) {
    return 'Ia pușculița · $amount';
  }

  @override
  String get goExact => 'A oprit fix pe START';

  @override
  String get sendJail => 'La pârnaie';

  @override
  String leaveJailPay(Object amount) {
    return 'Plătește $amount și ieși';
  }

  @override
  String get useJailCard => 'Folosește cardul de ieșire';

  @override
  String get gainJailCard => 'A primit card de ieșire';

  @override
  String get declareBankruptcy => 'Declară faliment';

  @override
  String get bankruptTo => 'Cui îi datorează?';

  @override
  String get theBank => 'Banca';

  @override
  String bankruptConfirm(Object name) {
    return '$name predă fiecare titlu și fiecare ban. Doar Anulează mai poate întoarce asta.';
  }

  @override
  String get amount => 'Sumă';

  @override
  String get to => 'Către';

  @override
  String get from => 'De la';

  @override
  String get apply => 'Aplică';

  @override
  String get mortgaged => 'Ipotecat';

  @override
  String get unowned => 'Banca';

  @override
  String rentNow(Object amount) {
    return 'Chirie acum $amount';
  }

  @override
  String rentBlocked(int round) {
    return 'Hârtii până în runda $round';
  }

  @override
  String get rentBase => 'Chirie';

  @override
  String rentHouses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n case',
      one: '1 casă',
    );
    return '$_temp0';
  }

  @override
  String get rentHotel => 'Hotel';

  @override
  String houseCost(Object amount) {
    return 'Fiecare casă $amount';
  }

  @override
  String mortgageValue(Object amount) {
    return 'Ipotecă $amount';
  }

  @override
  String deedMortgage(Object amount) {
    return 'Ipotechează · +$amount';
  }

  @override
  String deedUnmortgage(Object amount) {
    return 'Ridică ipoteca · −$amount';
  }

  @override
  String deedBuild(Object amount) {
    return 'Construiește · −$amount';
  }

  @override
  String deedSell(Object amount) {
    return 'Vinde o clădire · +$amount';
  }

  @override
  String deedFaraFactura(Object amount) {
    return 'Fără factură · −$amount';
  }

  @override
  String get faraFacturaHint => '25% reducere, fără bon. Risc ANAF +15%.';

  @override
  String get utilOne => 'O utilitate: zaruri × 4';

  @override
  String get utilBoth => 'Ambele utilități: zaruri × 10';

  @override
  String get filterAll => 'Toate';

  @override
  String get filterBank => 'Banca';

  @override
  String get tradeTitle => 'Schimb';

  @override
  String tradeGives(Object name) {
    return '$name dă';
  }

  @override
  String get tradeExecute => 'Fă schimbul';

  @override
  String get tradeDone => 'Schimb tipărit';

  @override
  String get tradeEmpty => 'Alege ce dă fiecare parte.';

  @override
  String get jailCards => 'Carduri de ieșire';

  @override
  String get roSection => 'Afaceri dubioase';

  @override
  String get camatar => 'Cămătar';

  @override
  String get camatarDesc =>
      '15% pe rundă, fără întrebări. Ratezi două plăți și băieții îți iau cea mai ieftină stradă.';

  @override
  String camatarCap(Object amount) {
    return 'Maxim azi $amount';
  }

  @override
  String borrow(Object amount) {
    return 'Împrumută $amount';
  }

  @override
  String get repay => 'Dă înapoi';

  @override
  String repayAmount(Object amount) {
    return 'Dă înapoi $amount';
  }

  @override
  String loanOwes(Object amount, int rate) {
    return 'Datorează $amount · $rate%/rundă';
  }

  @override
  String get playerLoan => 'Împrumut între jucători';

  @override
  String get lender => 'Creditor';

  @override
  String get borrower => 'Datornic';

  @override
  String get ratePerRound => 'Dobândă pe rundă (%)';

  @override
  String lend(Object amount) {
    return 'Împrumută $amount';
  }

  @override
  String get loans => 'Împrumuturi';

  @override
  String get ciordeala => 'Ciordeală';

  @override
  String get ciordealaDesc =>
      '45% șanse să-i ușurezi de 12% din numerar (max 250). Dacă te prinde, plătești tu.';

  @override
  String get victim => 'Ținta';

  @override
  String get attempt => 'Încearcă';

  @override
  String cooldown(int n) {
    return 'Încă-ți tremură mâinile, mai ai $n runde';
  }

  @override
  String get shielded => 'Are mâna pe portofel';

  @override
  String stoleOk(Object amount, Object name) {
    return 'Curat! $amount de la $name.';
  }

  @override
  String stoleFail(Object name, Object amount) {
    return 'Prins cu mâna-n buzunar! Îi plătești lui $name $amount.';
  }

  @override
  String get pacanele => 'Păcănele';

  @override
  String get pacaneleDesc =>
      '57% pierzi · 40% dublezi · 3% JACKPOT ×4. O învârtire pe tură.';

  @override
  String get bet => 'Miză';

  @override
  String spin(Object amount) {
    return 'Învârte · $amount';
  }

  @override
  String maxBet(Object amount) {
    return 'Miză maximă $amount';
  }

  @override
  String slotLose(Object amount) {
    return 'Aparatul îți mulțumește pentru contribuție. −$amount';
  }

  @override
  String slotWin(Object amount) {
    return 'DUBLU! +$amount';
  }

  @override
  String slotJackpot(Object amount) {
    return 'JACKPOT!!! +$amount. Să nu afle ANAF-ul.';
  }

  @override
  String taxPromptTitle(Object name, Object rent) {
    return '$name a încasat $rent chirie';
  }

  @override
  String taxPromptBody(Object tax) {
    return 'ANAF-ul își vrea partea: $tax. Declari ca un cetățean model… sau nu?';
  }

  @override
  String declare(Object tax) {
    return 'Declară · plătește $tax';
  }

  @override
  String get evade => 'Evaziune · risc +10%';

  @override
  String get auditTitle => 'A VENIT ANAF-UL';

  @override
  String auditBody(Object name, Object evaded, Object fine) {
    return '$name, au găsit $evaded pe care ai „uitat” să-i declari. Amendă: $fine.';
  }

  @override
  String payFine(Object fine) {
    return 'Plătește amenda · $fine';
  }

  @override
  String bribe(Object cost, int chance) {
    return 'Șpagă · $cost · $chance% șanse';
  }

  @override
  String get bribeHint => 'Dacă nu ține, plătești ambele și intri la pârnaie.';

  @override
  String get auditCleanTitle => 'Control ANAF: curat';

  @override
  String auditCleanBody(Object name) {
    return 'Au scotocit tot ce are $name și n-au găsit nimic. Suspect. Riscul revine la 5%.';
  }

  @override
  String get dosarTitle => 'Dosar cu șină!';

  @override
  String dosarBody(Object property, Object fee) {
    return 'La dosarul pentru $property lipsește o ștampilă. Plătești $fee sau nu încasează chirie o rundă întreagă.';
  }

  @override
  String payStamp(Object fee) {
    return 'Plătește ștampila · $fee';
  }

  @override
  String get waitRound => 'Aștepți';

  @override
  String get macroInflation => 'Inflație';

  @override
  String get macroInflationBody =>
      'Totul +20%. START plătește mai mult, amenzile și taxele costă mai mult. Două runde.';

  @override
  String get macroRateHike => 'ROBOR-ul o ia razna';

  @override
  String get macroRateHikeBody =>
      'Dobânda la toate împrumuturile se dublează. Două runde.';

  @override
  String get macroBlackFriday => 'Black Friday';

  @override
  String get macroBlackFridayBody =>
      'Următoarea proprietate cumpărată e cu 15% mai ieftină. Primul venit, primul servit.';

  @override
  String get gotIt => 'Am înțeles';

  @override
  String get errInsufficientCash => 'Nu ajung banii.';

  @override
  String get errInvalidAmount => 'Introdu o sumă mai mare ca zero.';

  @override
  String get errSamePlayer => 'Alege doi jucători diferiți.';

  @override
  String get errPlayerBankrupt => 'Jucătorul ăsta e în faliment.';

  @override
  String get errAlreadyOwned => 'E deja a altcuiva.';

  @override
  String get errNotOwner => 'Titlul ăsta e al altcuiva.';

  @override
  String get errNotStreet => 'Doar pe străzi se construiește.';

  @override
  String get errIncompleteSet => 'Trebuie să ai toată culoarea.';

  @override
  String get errGroupMortgaged => 'Ridică întâi ipotecile din culoarea asta.';

  @override
  String get errUnevenBuilding => 'Construiește uniform pe toată culoarea.';

  @override
  String get errMaxBuildings => 'Are deja hotel.';

  @override
  String get errNoBuildings => 'Nu e nimic de vândut aici.';

  @override
  String get errGroupHasBuildings => 'Vinde întâi clădirile din culoarea asta.';

  @override
  String get errAlreadyMortgaged => 'E deja ipotecat.';

  @override
  String get errNotMortgaged => 'Nu e ipotecat.';

  @override
  String get errDiceRequired => 'Introdu suma zarurilor (2–12).';

  @override
  String get errTradeInvalid => 'Schimbul e gol.';

  @override
  String get errNotRomanian => 'Doar în Mod Românesc.';

  @override
  String get errPromptMissing => 'Decizia s-a luat deja.';

  @override
  String get errNoJailCard => 'Niciun card de ieșire.';

  @override
  String get errNotInJail => 'Nu e la pârnaie.';

  @override
  String get errLoanAlreadyActive => 'Achită-te întâi la cămătar.';

  @override
  String get errLoanOverCap => 'Cămătarul nu dă atât.';

  @override
  String get errGamblingWithLoan => 'Nu joci păcănele pe bani împrumutați.';

  @override
  String get errGamblingTooPoor => 'Ai nevoie de cel puțin 100 ca să joci.';

  @override
  String get errAlreadySpun => 'O învârtire pe tură.';

  @override
  String get errBetTooHigh => 'Miza trece de limită.';

  @override
  String get errThiefCooldown => 'Stai cuminte câteva runde.';

  @override
  String get errVictimShielded => 'Are mâna pe portofel.';

  @override
  String get lgGameStarted => 'Carnet deschis';

  @override
  String lgGo(Object name) {
    return '$name a trecut de START';
  }

  @override
  String lgGoExact(Object name) {
    return '$name a oprit pe START';
  }

  @override
  String lgRent(Object from, Object to, Object property) {
    return '$from → $to · $property';
  }

  @override
  String lgPurchase(Object name, Object property) {
    return '$name a cumpărat $property';
  }

  @override
  String lgAuction(Object name, Object property) {
    return '$name a câștigat $property la licitație';
  }

  @override
  String lgBuildHouse(Object name, Object property) {
    return '$name a construit pe $property';
  }

  @override
  String lgBuildHotel(Object name, Object property) {
    return '$name a pus hotel pe $property';
  }

  @override
  String lgSell(Object name, Object property) {
    return '$name a vândut o clădire pe $property';
  }

  @override
  String lgMortgage(Object name, Object property) {
    return '$name a ipotecat $property';
  }

  @override
  String lgUnmortgage(Object name, Object property) {
    return '$name a ridicat ipoteca pe $property';
  }

  @override
  String lgTransfer(Object from, Object to) {
    return '$from → $to';
  }

  @override
  String lgBankPayout(Object name) {
    return 'Banca → $name';
  }

  @override
  String lgBankPayment(Object name) {
    return '$name → Banca';
  }

  @override
  String lgTax(Object name) {
    return '$name a plătit o taxă';
  }

  @override
  String lgPotClaim(Object name) {
    return '$name a luat pușculița';
  }

  @override
  String lgTrade(Object a, Object b) {
    return 'Schimb $a ⇄ $b';
  }

  @override
  String lgJailIn(Object name) {
    return '$name a intrat la pârnaie';
  }

  @override
  String lgJailOut(Object name) {
    return '$name a plătit și a ieșit';
  }

  @override
  String lgJailCardGained(Object name) {
    return '$name a primit card de ieșire';
  }

  @override
  String lgJailCardUsed(Object name) {
    return '$name a folosit cardul de ieșire';
  }

  @override
  String lgBankruptcy(Object name) {
    return '$name a dat faliment';
  }

  @override
  String lgTaxDeclared(Object name) {
    return '$name a declarat impozitul pe chirie';
  }

  @override
  String lgTaxEvaded(Object name) {
    return '$name a ocolit impozitul pe chirie';
  }

  @override
  String lgFaraFactura(Object name) {
    return '$name a construit fără factură';
  }

  @override
  String lgAuditClean(Object name) {
    return 'Control ANAF la $name: curat';
  }

  @override
  String lgAuditFine(Object name) {
    return '$name a plătit amenda ANAF';
  }

  @override
  String lgBribeOk(Object name) {
    return 'Șpaga lui $name a mers';
  }

  @override
  String lgBribeFail(Object name) {
    return 'Șpaga lui $name n-a mers';
  }

  @override
  String lgCamatar(Object name) {
    return '$name s-a împrumutat la cămătar';
  }

  @override
  String lgInterest(Object name) {
    return '$name a plătit dobânda';
  }

  @override
  String lgMissed(Object name) {
    return '$name a ratat o rată';
  }

  @override
  String lgSeizure(Object property) {
    return 'Cămătarul a luat $property';
  }

  @override
  String lgRepaid(Object name) {
    return '$name a dat bani înapoi';
  }

  @override
  String lgP2p(Object from, Object to) {
    return '$from i-a împrumutat lui $to';
  }

  @override
  String lgPickOk(Object thief, Object victim) {
    return '$thief l-a ciordit pe $victim';
  }

  @override
  String lgPickFail(Object thief, Object victim) {
    return '$thief a fost prins de $victim';
  }

  @override
  String lgSlot(Object name) {
    return '$name a jucat la păcănele';
  }

  @override
  String lgDosarStamp(Object name) {
    return '$name a plătit ștampila';
  }

  @override
  String lgDosarWait(Object property) {
    return '$property așteaptă hârtiile';
  }

  @override
  String lgMacro(Object event) {
    return 'Eveniment macro: $event';
  }

  @override
  String get prBase => 'chirie de bază';

  @override
  String prFullSet(Object base) {
    return '2× culoare completă · bază $base';
  }

  @override
  String prHouses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n case',
      one: '1 casă',
    );
    return '$_temp0';
  }

  @override
  String get prHotel => 'hotel';

  @override
  String prRailroads(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gări',
      one: '1 gară',
    );
    return '$_temp0';
  }

  @override
  String prUtility(int dice, int mult) {
    return 'zaruri $dice × $mult';
  }

  @override
  String get prMortgaged => 'ipotecat · fără chirie';

  @override
  String get prJail => 'proprietar la pârnaie · fără chirie';

  @override
  String get prDosar => 'hârtii în lucru · fără chirie';

  @override
  String prUnmortgage(Object value) {
    return '$value + 10% dobândă';
  }

  @override
  String prDiscount(Object list) {
    return 'Black Friday · preț $list';
  }

  @override
  String prRisk(int risk) {
    return 'risc ANAF acum $risk%';
  }

  @override
  String prFine(Object evaded) {
    return 'ascuns $evaded × 2 + 100';
  }

  @override
  String prBribeOk(int chance, Object fine) {
    return '$chance% șanse · amenda de $fine iertată';
  }

  @override
  String prBribeFail(Object bribe, Object fine) {
    return 'șpagă $bribe + amendă $fine · direct la pârnaie';
  }

  @override
  String prBet(Object bet) {
    return 'miză $bet';
  }

  @override
  String prRate(int rate) {
    return '$rate% pe rundă';
  }

  @override
  String prMissed(int rate, int n) {
    return '$rate% capitalizat · rata ratată #$n';
  }

  @override
  String prLeft(Object amount) {
    return 'mai are $amount';
  }

  @override
  String get prPaidOff => 'achitat';

  @override
  String prBuildings(Object amount) {
    return 'clădiri vândute cu $amount';
  }

  @override
  String prUntil(int round) {
    return 'fără chirie până în runda $round';
  }

  @override
  String prTaxBase(Object base) {
    return 'bază $base + inflație';
  }

  @override
  String prOnRent(Object rent) {
    return '15% din $rent';
  }

  @override
  String prTrade(Object a, Object b) {
    return '$a ⇄ $b';
  }

  @override
  String get grpBrown => 'Maro';

  @override
  String get grpLightBlue => 'Bleu';

  @override
  String get grpPink => 'Roz';

  @override
  String get grpOrange => 'Portocaliu';

  @override
  String get grpRed => 'Roșu';

  @override
  String get grpYellow => 'Galben';

  @override
  String get grpGreen => 'Verde';

  @override
  String get grpDarkBlue => 'Bleumarin';

  @override
  String get grpRailroad => 'Gări';

  @override
  String get grpUtility => 'Utilități';

  @override
  String get stampPaid => 'PLĂTIT';

  @override
  String get stampIn => 'ÎNCASAT';

  @override
  String get stampAnaf => 'ANAF';

  @override
  String get stampStorno => 'STORNO';

  @override
  String get stampSeized => 'SECHESTRU';

  @override
  String get stampDosar => 'DOSAR';

  @override
  String prHid(Object amount, int risk) {
    return 'ascuns $amount · risc ANAF acum $risk%';
  }

  @override
  String prFaraFactura(Object saved, int risk) {
    return 'fără bon · economisit $saved · risc ANAF acum $risk%';
  }

  @override
  String get faultOffline =>
      'Nu ești conectat la gazdă. Așteaptă să revină legătura.';

  @override
  String get faultTimeout => 'Gazda n-a răspuns la timp. Mai încearcă o dată.';

  @override
  String get faultMalformed => 'Gazda n-a înțeles mutarea asta.';

  @override
  String get faultUnknownCommand =>
      'Gazda are un Carnet mai vechi, care nu știe încă asta.';

  @override
  String get faultForbidden => 'Decizia asta ține de alt telefon.';

  @override
  String get faultFailed => 'Gazda a refuzat mutarea.';

  @override
  String get joinUnreachable =>
      'Nu răspunde nimeni la adresa asta. Verifică să fiți pe același Wi-Fi.';

  @override
  String get joinTimeout => 'Gazda nu ți-a răspuns la salut. Mai încearcă.';

  @override
  String get joinBadRoom => 'Codul camerei e greșit.';

  @override
  String get joinProtocol =>
      'Gazda are altă versiune de Carnet. Actualizați ambele telefoane.';

  @override
  String get joinKicked => 'Gazda te-a poftit afară de la masă.';

  @override
  String get joinHostClosed => 'Gazda a strâns masa.';

  @override
  String get playTogether => 'Jucați împreună';

  @override
  String get playTogetherIntro =>
      'Un telefon ține banca, celelalte intră pe același Wi-Fi. Fiecare telefon poate fi un jucător și își ține secretele departe de ANAF.';

  @override
  String get playTogetherSetupHint =>
      'Toți cei de pe același Wi-Fi pot urmări jocul de pe telefonul lor.';

  @override
  String get startAndHost => 'Pornește și deschide pe Wi-Fi';

  @override
  String get hostSection => 'Ține tu masa';

  @override
  String get hostStart => 'Deschide masa';

  @override
  String get hostStop => 'Strânge masa';

  @override
  String get hostNeedsGame =>
      'Pornește întâi un joc, apoi deschide-l din meniul jocului.';

  @override
  String get hostFailed => 'Masa nu s-a putut deschide în rețeaua asta.';

  @override
  String get hostAddress => 'Adresa';

  @override
  String get hostNoAddress =>
      'N-am găsit nicio adresă Wi-Fi. Conectează-te la Wi-Fi, apoi strânge și redeschide masa.';

  @override
  String get roomCode => 'Codul camerei';

  @override
  String get roomCodeHint => '4 cifre';

  @override
  String get devicesHeader => 'Telefoane la masă';

  @override
  String get noDevices =>
      'Niciun telefon încă. Ceilalți intră cu adresa și codul de mai sus.';

  @override
  String get deviceWatching => 'se uită';

  @override
  String get deviceOffline => 'deconectat';

  @override
  String kickDevice(String name) {
    return 'Scoate-l pe $name';
  }

  @override
  String get thisDevicePlays => 'Telefonul ăsta joacă drept';

  @override
  String get wholeTable => 'Toată masa';

  @override
  String get justWatching => 'Doar mă uit';

  @override
  String get seatTaken => 'Locul e deja ocupat de alt telefon.';

  @override
  String get joinSection => 'Intră la o masă';

  @override
  String get nearbyTables => 'Mese din apropiere';

  @override
  String get searchingTables => 'Caut mese pe Wi-Fi-ul ăsta…';

  @override
  String get hostAddressLabel => 'Adresa gazdei';

  @override
  String get join => 'Intră';

  @override
  String get joining => 'Intru…';

  @override
  String get badAddress =>
      'Asta nu arată a adresă, de exemplu 192.168.1.20:47474.';

  @override
  String get badCode => 'Codul camerei are 4 cifre.';

  @override
  String get webJoinOnly =>
      'Un browser poate intra la o masă, dar nu poate ține una. Dacă pagina e pe https, browserul poate bloca legătura; folosește aplicația.';

  @override
  String joinedTo(String address) {
    return 'Gazda $address';
  }

  @override
  String get pickSeat => 'Cine ești?';

  @override
  String get leaveTable => 'Pleacă de la masă';

  @override
  String get goToTable => 'Mergi la masă';

  @override
  String netHosting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de telefoane',
      few: '$count telefoane',
      one: '1 telefon',
      zero: 'niciun telefon',
    );
    return 'Gazdă · $_temp0';
  }

  @override
  String get netConnected => 'Conectat';

  @override
  String get netConnecting => 'Mă conectez…';

  @override
  String get netReconnecting => 'Reconectare…';

  @override
  String get netDisconnected => 'Deconectat';

  @override
  String get undoHostOnly => 'Doar gazda poate da înapoi';

  @override
  String lgTaxSealed(String name) {
    return '$name s-a înțeles cu fiscul între patru ochi';
  }

  @override
  String get classicNames => 'Nume clasice de străzi';

  @override
  String get classicNamesDesc =>
      'Afișează numele americane de pe tabla clasică, ca să se potrivească cu a ta. Prețurile și chiriile rămân aceleași.';

  @override
  String get plusTitle => 'Carnet Plus';

  @override
  String get plusPitch =>
      'Modul Românesc, pe viață. O singură plată. Fără abonament, fără reclame.';

  @override
  String get plusPerkRules =>
      'Toate regulile Modului Românesc: impozitul de 15% pe chirie, pe care-l poți ocoli, controalele ANAF, șpaga, cămătarii, păcănelele, dosarul cu șină și ROBOR-ul.';

  @override
  String get plusPerkTable =>
      'Îl cumpără doar gazda. Toți cei care intră prin Wi-Fi joacă și ei Mod Românesc.';

  @override
  String get plusPerkVanilla => 'Modul Clasic rămâne gratuit, cu tot ce are.';

  @override
  String plusBuy(String price) {
    return 'Deblochează cu $price';
  }

  @override
  String get plusBuyNoPrice => 'Deblochează Carnet Plus';

  @override
  String get plusRestore => 'Restaurează achiziția';

  @override
  String get plusOwned =>
      'Carnet Plus e deblocat pe acest dispozitiv. Mulțumim!';

  @override
  String get plusTrialNote => 'Primul joc în Mod Românesc e din partea casei.';

  @override
  String get plusTrialUsed =>
      'Ai jucat jocul gratuit în Mod Românesc. Carnet Plus îl ține în viață.';

  @override
  String get plusPending =>
      'Plata așteaptă aprobarea. Modul Românesc se deblochează când confirmă magazinul.';

  @override
  String get plusFailed =>
      'N-am putut ajunge la magazin. Mai încearcă puțin mai târziu.';

  @override
  String get plusNothingToRestore =>
      'Nu există nicio achiziție Carnet Plus pe acest cont de magazin.';

  @override
  String get plusBadgeTrial => 'Primul joc gratis';

  @override
  String get plusStampOwned => 'ACHITAT';
}
