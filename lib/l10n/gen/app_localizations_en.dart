// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Carnet';

  @override
  String get navTable => 'Table';

  @override
  String get navDeeds => 'Deeds';

  @override
  String get navTrade => 'Trade';

  @override
  String get navPassbook => 'Passbook';

  @override
  String roundN(int n) {
    return 'Round $n';
  }

  @override
  String get modeVanilla => 'Vanilla';

  @override
  String get modeRomanian => 'Mod Românesc';

  @override
  String get undo => 'Undo';

  @override
  String get undoLast => 'Undo last line';

  @override
  String get nothingToUndo => 'Nothing to undo';

  @override
  String get cash => 'Cash';

  @override
  String get netWorth => 'Net worth';

  @override
  String get worth => 'Worth';

  @override
  String get player => 'Player';

  @override
  String turnOf(Object name) {
    return '$name\'s turn';
  }

  @override
  String endTurnTo(Object name) {
    return 'Pass to $name';
  }

  @override
  String get actionRent => 'Pay rent';

  @override
  String get actionGo => 'Pass GO';

  @override
  String get actionBuy => 'Buy';

  @override
  String get actionTrade => 'Trade';

  @override
  String get actionMore => 'More';

  @override
  String deedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deeds',
      one: '1 deed',
      zero: 'No deeds',
    );
    return '$_temp0';
  }

  @override
  String jailCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jail cards',
      one: '1 jail card',
    );
    return '$_temp0';
  }

  @override
  String get inJail => 'In jail';

  @override
  String get inDebt => 'In debt';

  @override
  String get inDebtHint => 'Mortgage, sell buildings, or declare bankruptcy.';

  @override
  String get bankrupt => 'Bankrupt';

  @override
  String auditRisk(Object pct) {
    return 'ANAF risk $pct%';
  }

  @override
  String evadedAmount(Object amount) {
    return 'Hidden $amount';
  }

  @override
  String pot(Object amount) {
    return 'Pot $amount';
  }

  @override
  String macroActive(Object event, int round) {
    return '$event through round $round';
  }

  @override
  String get emptyPassbook =>
      'Nothing printed yet. Every payment lands here with its math.';

  @override
  String get recentLines => 'Latest in the passbook';

  @override
  String get seeAll => 'Open passbook';

  @override
  String get setupTitle => 'New game';

  @override
  String get setupPlayers => 'Players';

  @override
  String get addPlayer => 'Add player';

  @override
  String playerNameHint(int n) {
    return 'Player $n';
  }

  @override
  String get removePlayer => 'Remove';

  @override
  String get startingCash => 'Starting cash';

  @override
  String get goSalary => 'GO salary';

  @override
  String get gameMode => 'Game mode';

  @override
  String get modeVanillaDesc => 'Standard rules. A fast, honest bank.';

  @override
  String get modeRomanianDesc =>
      'Income tax you can dodge, ANAF audits, șpagă, cămătari, păcănele. Your accountant has left the chat.';

  @override
  String get houseRules => 'House rules';

  @override
  String get ruleFreeParking => 'Free Parking pot';

  @override
  String get ruleFreeParkingDesc => 'Fines and taxes pile into a jackpot.';

  @override
  String get ruleDoubleGo => 'Double cash on exact GO';

  @override
  String get ruleDoubleGoDesc => 'Landing right on GO pays twice.';

  @override
  String get ruleNoRentJail => 'No rent in jail';

  @override
  String get ruleNoRentJailDesc => 'A jailed owner collects nothing.';

  @override
  String get startGame => 'Open the passbook';

  @override
  String get needTwoPlayers => 'Add at least two players.';

  @override
  String get continueGame => 'Continue game';

  @override
  String get newGame => 'New game';

  @override
  String get newGameConfirm => 'Close this passbook for good and start over?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get done => 'Done';

  @override
  String get language => 'Language';

  @override
  String get settings => 'Game menu';

  @override
  String get payRentTitle => 'Who landed where?';

  @override
  String get payer => 'Payer';

  @override
  String get property => 'Property';

  @override
  String get diceTotal => 'Dice total';

  @override
  String payAmount(Object amount) {
    return 'Pay $amount';
  }

  @override
  String get pickDeed => 'Pick a deed';

  @override
  String get noRentableDeeds => 'Nobody owns anything yet.';

  @override
  String get buyTitle => 'Buy a deed';

  @override
  String buyFor(Object amount) {
    return 'Buy · $amount';
  }

  @override
  String get auction => 'Auction';

  @override
  String auctionTitle(Object property) {
    return 'Auction · $property';
  }

  @override
  String get highBid => 'High bid';

  @override
  String get noBids => 'No bids yet';

  @override
  String sellTo(Object name, Object amount) {
    return 'Sell to $name · $amount';
  }

  @override
  String timeLeft(int s) {
    return '${s}s';
  }

  @override
  String get allSold => 'Every deed is owned.';

  @override
  String get moreTitle => 'More moves';

  @override
  String get payTax => 'Pay tax or fine';

  @override
  String get incomeTax => 'Income tax';

  @override
  String get luxuryTax => 'Luxury tax';

  @override
  String get otherAmount => 'Other amount';

  @override
  String get receiveBank => 'Collect from the bank';

  @override
  String get payPlayer => 'Pay another player';

  @override
  String claimPot(Object amount) {
    return 'Claim the pot · $amount';
  }

  @override
  String get goExact => 'Landed exactly on GO';

  @override
  String get sendJail => 'Go to jail';

  @override
  String leaveJailPay(Object amount) {
    return 'Pay $amount to leave jail';
  }

  @override
  String get useJailCard => 'Use a jail card';

  @override
  String get gainJailCard => 'Got a jail card';

  @override
  String get declareBankruptcy => 'Declare bankruptcy';

  @override
  String get bankruptTo => 'Who is owed?';

  @override
  String get theBank => 'The bank';

  @override
  String bankruptConfirm(Object name) {
    return '$name hands over every deed and coin. Only Undo can reverse it.';
  }

  @override
  String get amount => 'Amount';

  @override
  String get to => 'To';

  @override
  String get from => 'From';

  @override
  String get apply => 'Apply';

  @override
  String get mortgaged => 'Mortgaged';

  @override
  String get unowned => 'Bank';

  @override
  String rentNow(Object amount) {
    return 'Rent now $amount';
  }

  @override
  String rentBlocked(int round) {
    return 'Paperwork until round $round';
  }

  @override
  String get rentBase => 'Rent';

  @override
  String rentHouses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n houses',
      one: '1 house',
    );
    return '$_temp0';
  }

  @override
  String get rentHotel => 'Hotel';

  @override
  String houseCost(Object amount) {
    return 'Each house $amount';
  }

  @override
  String mortgageValue(Object amount) {
    return 'Mortgage $amount';
  }

  @override
  String deedMortgage(Object amount) {
    return 'Mortgage · +$amount';
  }

  @override
  String deedUnmortgage(Object amount) {
    return 'Lift mortgage · −$amount';
  }

  @override
  String deedBuild(Object amount) {
    return 'Build · −$amount';
  }

  @override
  String deedSell(Object amount) {
    return 'Sell building · +$amount';
  }

  @override
  String deedFaraFactura(Object amount) {
    return 'Fără factură · −$amount';
  }

  @override
  String get faraFacturaHint => '25% off, no receipt. ANAF risk +15%.';

  @override
  String get utilOne => 'One utility: dice × 4';

  @override
  String get utilBoth => 'Both utilities: dice × 10';

  @override
  String get filterAll => 'All';

  @override
  String get filterBank => 'Bank';

  @override
  String get tradeTitle => 'Trade';

  @override
  String tradeGives(Object name) {
    return '$name gives';
  }

  @override
  String get tradeExecute => 'Swap everything';

  @override
  String get tradeDone => 'Trade printed';

  @override
  String get tradeEmpty => 'Pick what each side hands over.';

  @override
  String get jailCards => 'Jail cards';

  @override
  String get roSection => 'Shady business';

  @override
  String get camatar => 'Cămătar';

  @override
  String get camatarDesc =>
      '15% a round, no questions asked. Miss two payments and the boys take your cheapest street.';

  @override
  String camatarCap(Object amount) {
    return 'Max today $amount';
  }

  @override
  String borrow(Object amount) {
    return 'Borrow $amount';
  }

  @override
  String get repay => 'Repay';

  @override
  String repayAmount(Object amount) {
    return 'Repay $amount';
  }

  @override
  String loanOwes(Object amount, int rate) {
    return 'Owes $amount · $rate%/round';
  }

  @override
  String get playerLoan => 'Player loan';

  @override
  String get lender => 'Lender';

  @override
  String get borrower => 'Borrower';

  @override
  String get ratePerRound => 'Interest per round (%)';

  @override
  String lend(Object amount) {
    return 'Lend $amount';
  }

  @override
  String get loans => 'Loans';

  @override
  String get ciordeala => 'Ciordeală';

  @override
  String get ciordealaDesc =>
      '45% to lift 12% of their cash (max 250). Get caught and you pay them.';

  @override
  String get victim => 'Mark';

  @override
  String get attempt => 'Try it';

  @override
  String cooldown(int n) {
    return 'Hands still shaking, $n more rounds';
  }

  @override
  String get shielded => 'Watching their pockets';

  @override
  String stoleOk(Object amount, Object name) {
    return 'Clean lift! $amount from $name.';
  }

  @override
  String stoleFail(Object name, Object amount) {
    return 'Caught red-handed! You pay $name $amount.';
  }

  @override
  String get pacanele => 'Păcănele';

  @override
  String get pacaneleDesc =>
      '57% lose · 40% double · 3% JACKPOT ×4. One spin a turn.';

  @override
  String get bet => 'Bet';

  @override
  String spin(Object amount) {
    return 'Spin · $amount';
  }

  @override
  String maxBet(Object amount) {
    return 'Max bet $amount';
  }

  @override
  String slotLose(Object amount) {
    return 'The machine thanks you for your contribution. −$amount';
  }

  @override
  String slotWin(Object amount) {
    return 'DUBLU! +$amount';
  }

  @override
  String slotJackpot(Object amount) {
    return 'JACKPOT!!! +$amount. Nobody tell ANAF.';
  }

  @override
  String taxPromptTitle(Object name, Object rent) {
    return '$name pocketed $rent in rent';
  }

  @override
  String taxPromptBody(Object tax) {
    return 'ANAF wants its cut: $tax. Declare like a model citizen… or not?';
  }

  @override
  String declare(Object tax) {
    return 'Declare · pay $tax';
  }

  @override
  String get evade => 'Evade · risk +10%';

  @override
  String get auditTitle => 'ANAF IS AT THE DOOR';

  @override
  String auditBody(Object name, Object evaded, Object fine) {
    return '$name, they found $evaded you \"forgot\" to declare. Fine: $fine.';
  }

  @override
  String payFine(Object fine) {
    return 'Pay the fine · $fine';
  }

  @override
  String bribe(Object cost, int chance) {
    return 'Șpagă · $cost · $chance% odds';
  }

  @override
  String get bribeHint => 'Fail and you pay both, then go to jail.';

  @override
  String get auditCleanTitle => 'ANAF audit: clean';

  @override
  String auditCleanBody(Object name) {
    return 'They went through everything $name owns and found nothing. Suspicious. Risk back to 5%.';
  }

  @override
  String get dosarTitle => 'Dosar cu șină!';

  @override
  String dosarBody(Object property, Object fee) {
    return 'The file for $property is missing a stamp. Pay $fee, or it collects no rent for a full round.';
  }

  @override
  String payStamp(Object fee) {
    return 'Pay the stamp · $fee';
  }

  @override
  String get waitRound => 'Wait it out';

  @override
  String get macroInflation => 'Inflation';

  @override
  String get macroInflationBody =>
      'Prices up 20%. GO pays more, fines and taxes cost more. Two rounds.';

  @override
  String get macroRateHike => 'ROBOR goes brrr';

  @override
  String get macroRateHikeBody => 'Interest on every loan doubles. Two rounds.';

  @override
  String get macroBlackFriday => 'Black Friday';

  @override
  String get macroBlackFridayBody =>
      'The next property bought is 15% off. First come, first served.';

  @override
  String get gotIt => 'Got it';

  @override
  String get errInsufficientCash => 'Not enough cash.';

  @override
  String get errInvalidAmount => 'Enter an amount above zero.';

  @override
  String get errSamePlayer => 'Pick two different players.';

  @override
  String get errPlayerBankrupt => 'That player is bankrupt.';

  @override
  String get errAlreadyOwned => 'Someone already owns that.';

  @override
  String get errNotOwner => 'That deed belongs to someone else.';

  @override
  String get errNotStreet => 'Only streets take buildings.';

  @override
  String get errIncompleteSet => 'Own the whole colour set first.';

  @override
  String get errGroupMortgaged => 'Lift the mortgages in this set first.';

  @override
  String get errUnevenBuilding => 'Build evenly across the set.';

  @override
  String get errMaxBuildings => 'Already has a hotel.';

  @override
  String get errNoBuildings => 'Nothing to sell here.';

  @override
  String get errGroupHasBuildings => 'Sell the buildings in this set first.';

  @override
  String get errAlreadyMortgaged => 'Already mortgaged.';

  @override
  String get errNotMortgaged => 'Not mortgaged.';

  @override
  String get errDiceRequired => 'Enter the dice total (2–12).';

  @override
  String get errTradeInvalid => 'The trade is empty.';

  @override
  String get errNotRomanian => 'Only in Mod Românesc.';

  @override
  String get errPromptMissing => 'That decision was already made.';

  @override
  String get errNoJailCard => 'No jail card to use.';

  @override
  String get errNotInJail => 'Not in jail.';

  @override
  String get errLoanAlreadyActive =>
      'Pay off the cămătar before borrowing again.';

  @override
  String get errLoanOverCap => 'The cămătar won\'t lend that much.';

  @override
  String get errGamblingWithLoan => 'No gambling on borrowed money.';

  @override
  String get errGamblingTooPoor => 'Need at least 100 cash to play.';

  @override
  String get errAlreadySpun => 'One spin a turn.';

  @override
  String get errBetTooHigh => 'Bet over the limit.';

  @override
  String get errThiefCooldown => 'Lay low for a few rounds.';

  @override
  String get errVictimShielded => 'They\'re watching their pockets.';

  @override
  String get lgGameStarted => 'Passbook opened';

  @override
  String lgGo(Object name) {
    return '$name passed GO';
  }

  @override
  String lgGoExact(Object name) {
    return '$name landed on GO';
  }

  @override
  String lgRent(Object from, Object to, Object property) {
    return '$from → $to · $property';
  }

  @override
  String lgPurchase(Object name, Object property) {
    return '$name bought $property';
  }

  @override
  String lgAuction(Object name, Object property) {
    return '$name won $property at auction';
  }

  @override
  String lgBuildHouse(Object name, Object property) {
    return '$name built on $property';
  }

  @override
  String lgBuildHotel(Object name, Object property) {
    return '$name put a hotel on $property';
  }

  @override
  String lgSell(Object name, Object property) {
    return '$name sold a building on $property';
  }

  @override
  String lgMortgage(Object name, Object property) {
    return '$name mortgaged $property';
  }

  @override
  String lgUnmortgage(Object name, Object property) {
    return '$name lifted the mortgage on $property';
  }

  @override
  String lgTransfer(Object from, Object to) {
    return '$from → $to';
  }

  @override
  String lgBankPayout(Object name) {
    return 'Bank → $name';
  }

  @override
  String lgBankPayment(Object name) {
    return '$name → Bank';
  }

  @override
  String lgTax(Object name) {
    return '$name paid a tax';
  }

  @override
  String lgPotClaim(Object name) {
    return '$name claimed the pot';
  }

  @override
  String lgTrade(Object a, Object b) {
    return '$a ⇄ $b trade';
  }

  @override
  String lgJailIn(Object name) {
    return '$name went to jail';
  }

  @override
  String lgJailOut(Object name) {
    return '$name paid out of jail';
  }

  @override
  String lgJailCardGained(Object name) {
    return '$name got a jail card';
  }

  @override
  String lgJailCardUsed(Object name) {
    return '$name used a jail card';
  }

  @override
  String lgBankruptcy(Object name) {
    return '$name went bankrupt';
  }

  @override
  String lgTaxDeclared(Object name) {
    return '$name declared rent tax';
  }

  @override
  String lgTaxEvaded(Object name) {
    return '$name dodged rent tax';
  }

  @override
  String lgFaraFactura(Object name) {
    return '$name built fără factură';
  }

  @override
  String lgAuditClean(Object name) {
    return 'ANAF audited $name: clean';
  }

  @override
  String lgAuditFine(Object name) {
    return '$name paid the ANAF fine';
  }

  @override
  String lgBribeOk(Object name) {
    return '$name\'s șpagă worked';
  }

  @override
  String lgBribeFail(Object name) {
    return '$name\'s șpagă failed';
  }

  @override
  String lgCamatar(Object name) {
    return '$name borrowed from the cămătar';
  }

  @override
  String lgInterest(Object name) {
    return '$name paid loan interest';
  }

  @override
  String lgMissed(Object name) {
    return '$name missed a loan payment';
  }

  @override
  String lgSeizure(Object property) {
    return 'The cămătar seized $property';
  }

  @override
  String lgRepaid(Object name) {
    return '$name repaid a loan';
  }

  @override
  String lgP2p(Object from, Object to) {
    return '$from lent to $to';
  }

  @override
  String lgPickOk(Object thief, Object victim) {
    return '$thief pickpocketed $victim';
  }

  @override
  String lgPickFail(Object thief, Object victim) {
    return '$thief got caught by $victim';
  }

  @override
  String lgSlot(Object name) {
    return '$name spun the păcănele';
  }

  @override
  String lgDosarStamp(Object name) {
    return '$name paid the dosar stamp';
  }

  @override
  String lgDosarWait(Object property) {
    return '$property waits on paperwork';
  }

  @override
  String lgMacro(Object event) {
    return 'Macro event: $event';
  }

  @override
  String get prBase => 'base rent';

  @override
  String prFullSet(Object base) {
    return '2× full set · base $base';
  }

  @override
  String prHouses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n houses',
      one: '1 house',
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
      other: '$n railroads',
      one: '1 railroad',
    );
    return '$_temp0';
  }

  @override
  String prUtility(int dice, int mult) {
    return 'dice $dice × $mult';
  }

  @override
  String get prMortgaged => 'mortgaged · no rent';

  @override
  String get prJail => 'owner in jail · no rent';

  @override
  String get prDosar => 'paperwork pending · no rent';

  @override
  String prUnmortgage(Object value) {
    return '$value + 10% interest';
  }

  @override
  String prDiscount(Object list) {
    return 'Black Friday · list $list';
  }

  @override
  String prRisk(int risk) {
    return 'ANAF risk now $risk%';
  }

  @override
  String prFine(Object evaded) {
    return 'hidden $evaded × 2 + 100';
  }

  @override
  String prBribeOk(int chance, Object fine) {
    return '$chance% odds · fine $fine waived';
  }

  @override
  String prBribeFail(Object bribe, Object fine) {
    return 'bribe $bribe + fine $fine · off to jail';
  }

  @override
  String prBet(Object bet) {
    return 'bet $bet';
  }

  @override
  String prRate(int rate) {
    return '$rate% per round';
  }

  @override
  String prMissed(int rate, int n) {
    return '$rate% compounded · miss #$n';
  }

  @override
  String prLeft(Object amount) {
    return '$amount left';
  }

  @override
  String get prPaidOff => 'paid off';

  @override
  String prBuildings(Object amount) {
    return 'buildings sold for $amount';
  }

  @override
  String prUntil(int round) {
    return 'no rent through round $round';
  }

  @override
  String prTaxBase(Object base) {
    return 'base $base + inflation';
  }

  @override
  String prOnRent(Object rent) {
    return '15% of $rent';
  }

  @override
  String prTrade(Object a, Object b) {
    return '$a ⇄ $b';
  }

  @override
  String get grpBrown => 'Brown';

  @override
  String get grpLightBlue => 'Light blue';

  @override
  String get grpPink => 'Pink';

  @override
  String get grpOrange => 'Orange';

  @override
  String get grpRed => 'Red';

  @override
  String get grpYellow => 'Yellow';

  @override
  String get grpGreen => 'Green';

  @override
  String get grpDarkBlue => 'Dark blue';

  @override
  String get grpRailroad => 'Railroads';

  @override
  String get grpUtility => 'Utilities';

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
    return 'hid $amount · ANAF risk now $risk%';
  }

  @override
  String prFaraFactura(Object saved, int risk) {
    return 'no receipt · saved $saved · ANAF risk now $risk%';
  }

  @override
  String get faultOffline =>
      'Not connected to the host. Wait for the link to come back.';

  @override
  String get faultTimeout => 'The host didn\'t answer in time. Try again.';

  @override
  String get faultMalformed => 'The host couldn\'t read that move.';

  @override
  String get faultUnknownCommand =>
      'The host runs an older Carnet that can\'t do that yet.';

  @override
  String get faultForbidden => 'That decision belongs to another phone.';

  @override
  String get faultFailed => 'The host refused that move.';

  @override
  String get joinUnreachable =>
      'Nothing answered at that address. Check you\'re on the same Wi-Fi.';

  @override
  String get joinTimeout => 'The host didn\'t say hello. Try again.';

  @override
  String get joinBadRoom => 'Wrong room code.';

  @override
  String get joinProtocol =>
      'That host runs a different Carnet version. Update both phones.';

  @override
  String get joinKicked => 'The host removed this phone from the table.';

  @override
  String get joinHostClosed => 'The host closed the table.';

  @override
  String get playTogether => 'Play together';

  @override
  String get playTogetherIntro =>
      'One phone keeps the bank; the others join on the same Wi-Fi. Each phone can sit as one player and keep its ANAF secrets to itself.';

  @override
  String get playTogetherSetupHint =>
      'Everyone on the same Wi-Fi can follow the game on their own phone.';

  @override
  String get startAndHost => 'Start and open to Wi-Fi';

  @override
  String get hostSection => 'Host this table';

  @override
  String get hostStart => 'Open the table';

  @override
  String get hostStop => 'Close the table';

  @override
  String get hostNeedsGame =>
      'Start a game first, then open it to the table from the game menu.';

  @override
  String get hostFailed => 'Couldn\'t open the table on this network.';

  @override
  String get hostAddress => 'Address';

  @override
  String get hostNoAddress =>
      'No Wi-Fi address found. Connect to Wi-Fi, then close and reopen the table.';

  @override
  String get roomCode => 'Room code';

  @override
  String get roomCodeHint => '4 digits';

  @override
  String get devicesHeader => 'Phones at the table';

  @override
  String get noDevices =>
      'No phones yet. Others join with the address and code above.';

  @override
  String get deviceWatching => 'watching';

  @override
  String get deviceOffline => 'offline';

  @override
  String kickDevice(String name) {
    return 'Remove $name';
  }

  @override
  String get thisDevicePlays => 'This phone plays as';

  @override
  String get wholeTable => 'The whole table';

  @override
  String get justWatching => 'Just watching';

  @override
  String get seatTaken => 'Another phone already sits there.';

  @override
  String get joinSection => 'Join a table';

  @override
  String get nearbyTables => 'Tables nearby';

  @override
  String get searchingTables => 'Looking for tables on this Wi-Fi…';

  @override
  String get hostAddressLabel => 'Host address';

  @override
  String get join => 'Join';

  @override
  String get joining => 'Joining…';

  @override
  String get badAddress =>
      'That doesn\'t look like an address, e.g. 192.168.1.20:47474.';

  @override
  String get badCode => 'The room code has 4 digits.';

  @override
  String get webJoinOnly =>
      'A browser can join a table but can\'t host one. If this page is on https, the browser may block the connection; use the app instead.';

  @override
  String joinedTo(String address) {
    return 'Host $address';
  }

  @override
  String get pickSeat => 'Who are you?';

  @override
  String get leaveTable => 'Leave the table';

  @override
  String get goToTable => 'Go to the table';

  @override
  String netHosting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phones',
      one: '1 phone',
      zero: 'no phones',
    );
    return 'Host · $_temp0';
  }

  @override
  String get netConnected => 'Connected';

  @override
  String get netConnecting => 'Connecting…';

  @override
  String get netReconnecting => 'Reconnecting…';

  @override
  String get netDisconnected => 'Disconnected';

  @override
  String get undoHostOnly => 'Only the host can undo';

  @override
  String lgTaxSealed(String name) {
    return '$name settled the rent tax in private';
  }

  @override
  String get classicNames => 'Classic street names';

  @override
  String get classicNamesDesc =>
      'Show the US street names printed on the classic board, to match yours. Same prices and rents either way.';

  @override
  String get plusTitle => 'Carnet Plus';

  @override
  String get plusPitch =>
      'Mod Românesc, for good. One payment. No subscription, no ads.';

  @override
  String get plusPerkRules =>
      'Every Mod Românesc rule: the 15% rent tax you can dodge, ANAF audits, șpagă, cămătari, păcănele, the dosar cu șină and ROBOR.';

  @override
  String get plusPerkTable =>
      'Only the host needs it. Everyone who joins over Wi-Fi plays Mod Românesc too.';

  @override
  String get plusPerkVanilla =>
      'Vanilla Mode stays free, with everything in it.';

  @override
  String plusBuy(String price) {
    return 'Unlock for $price';
  }

  @override
  String get plusBuyNoPrice => 'Unlock Carnet Plus';

  @override
  String get plusRestore => 'Restore purchase';

  @override
  String get plusOwned => 'Carnet Plus is unlocked on this device. Mulțumim!';

  @override
  String get plusTrialNote => 'Your first Mod Românesc game is on the house.';

  @override
  String get plusTrialUsed =>
      'You\'ve played your free Mod Românesc game. Carnet Plus keeps it going.';

  @override
  String get plusPending =>
      'The purchase is waiting for approval. Mod Românesc unlocks once the store confirms it.';

  @override
  String get plusFailed => 'Couldn\'t reach the store. Try again in a moment.';

  @override
  String get plusNothingToRestore =>
      'No Carnet Plus purchase found for this store account.';

  @override
  String get plusBadgeTrial => '1st game free';

  @override
  String get plusStampOwned => 'ACHITAT';
}
