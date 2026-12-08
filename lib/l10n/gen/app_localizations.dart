import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ro.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ro')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Carnet'**
  String get appTitle;

  /// No description provided for @navTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get navTable;

  /// No description provided for @navDeeds.
  ///
  /// In en, this message translates to:
  /// **'Deeds'**
  String get navDeeds;

  /// No description provided for @navTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get navTrade;

  /// No description provided for @navPassbook.
  ///
  /// In en, this message translates to:
  /// **'Passbook'**
  String get navPassbook;

  /// No description provided for @roundN.
  ///
  /// In en, this message translates to:
  /// **'Round {n}'**
  String roundN(int n);

  /// No description provided for @modeVanilla.
  ///
  /// In en, this message translates to:
  /// **'Vanilla'**
  String get modeVanilla;

  /// No description provided for @modeRomanian.
  ///
  /// In en, this message translates to:
  /// **'Mod Românesc'**
  String get modeRomanian;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoLast.
  ///
  /// In en, this message translates to:
  /// **'Undo last line'**
  String get undoLast;

  /// No description provided for @nothingToUndo.
  ///
  /// In en, this message translates to:
  /// **'Nothing to undo'**
  String get nothingToUndo;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @worth.
  ///
  /// In en, this message translates to:
  /// **'Worth'**
  String get worth;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @turnOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String turnOf(Object name);

  /// No description provided for @endTurnTo.
  ///
  /// In en, this message translates to:
  /// **'Pass to {name}'**
  String endTurnTo(Object name);

  /// No description provided for @actionRent.
  ///
  /// In en, this message translates to:
  /// **'Pay rent'**
  String get actionRent;

  /// No description provided for @actionGo.
  ///
  /// In en, this message translates to:
  /// **'Pass GO'**
  String get actionGo;

  /// No description provided for @actionBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get actionBuy;

  /// No description provided for @actionTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get actionTrade;

  /// No description provided for @actionMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get actionMore;

  /// No description provided for @deedsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No deeds} =1{1 deed} other{{count} deeds}}'**
  String deedsCount(int count);

  /// No description provided for @jailCardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 jail card} other{{count} jail cards}}'**
  String jailCardsCount(int count);

  /// No description provided for @inJail.
  ///
  /// In en, this message translates to:
  /// **'In jail'**
  String get inJail;

  /// No description provided for @inDebt.
  ///
  /// In en, this message translates to:
  /// **'In debt'**
  String get inDebt;

  /// No description provided for @inDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Mortgage, sell buildings, or declare bankruptcy.'**
  String get inDebtHint;

  /// No description provided for @bankrupt.
  ///
  /// In en, this message translates to:
  /// **'Bankrupt'**
  String get bankrupt;

  /// No description provided for @auditRisk.
  ///
  /// In en, this message translates to:
  /// **'ANAF risk {pct}%'**
  String auditRisk(Object pct);

  /// No description provided for @evadedAmount.
  ///
  /// In en, this message translates to:
  /// **'Hidden {amount}'**
  String evadedAmount(Object amount);

  /// No description provided for @pot.
  ///
  /// In en, this message translates to:
  /// **'Pot {amount}'**
  String pot(Object amount);

  /// No description provided for @macroActive.
  ///
  /// In en, this message translates to:
  /// **'{event} through round {round}'**
  String macroActive(Object event, int round);

  /// No description provided for @emptyPassbook.
  ///
  /// In en, this message translates to:
  /// **'Nothing printed yet. Every payment lands here with its math.'**
  String get emptyPassbook;

  /// No description provided for @recentLines.
  ///
  /// In en, this message translates to:
  /// **'Latest in the passbook'**
  String get recentLines;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'Open passbook'**
  String get seeAll;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get setupTitle;

  /// No description provided for @setupPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get setupPlayers;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayer;

  /// No description provided for @playerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Player {n}'**
  String playerNameHint(int n);

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePlayer;

  /// No description provided for @startingCash.
  ///
  /// In en, this message translates to:
  /// **'Starting cash'**
  String get startingCash;

  /// No description provided for @goSalary.
  ///
  /// In en, this message translates to:
  /// **'GO salary'**
  String get goSalary;

  /// No description provided for @gameMode.
  ///
  /// In en, this message translates to:
  /// **'Game mode'**
  String get gameMode;

  /// No description provided for @modeVanillaDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard rules. A fast, honest bank.'**
  String get modeVanillaDesc;

  /// No description provided for @modeRomanianDesc.
  ///
  /// In en, this message translates to:
  /// **'Income tax you can dodge, ANAF audits, șpagă, cămătari, păcănele. Your accountant has left the chat.'**
  String get modeRomanianDesc;

  /// No description provided for @houseRules.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get houseRules;

  /// No description provided for @ruleFreeParking.
  ///
  /// In en, this message translates to:
  /// **'Free Parking pot'**
  String get ruleFreeParking;

  /// No description provided for @ruleFreeParkingDesc.
  ///
  /// In en, this message translates to:
  /// **'Fines and taxes pile into a jackpot.'**
  String get ruleFreeParkingDesc;

  /// No description provided for @ruleDoubleGo.
  ///
  /// In en, this message translates to:
  /// **'Double cash on exact GO'**
  String get ruleDoubleGo;

  /// No description provided for @ruleDoubleGoDesc.
  ///
  /// In en, this message translates to:
  /// **'Landing right on GO pays twice.'**
  String get ruleDoubleGoDesc;

  /// No description provided for @ruleNoRentJail.
  ///
  /// In en, this message translates to:
  /// **'No rent in jail'**
  String get ruleNoRentJail;

  /// No description provided for @ruleNoRentJailDesc.
  ///
  /// In en, this message translates to:
  /// **'A jailed owner collects nothing.'**
  String get ruleNoRentJailDesc;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Open the passbook'**
  String get startGame;

  /// No description provided for @needTwoPlayers.
  ///
  /// In en, this message translates to:
  /// **'Add at least two players.'**
  String get needTwoPlayers;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue game'**
  String get continueGame;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @newGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close this passbook for good and start over?'**
  String get newGameConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Game menu'**
  String get settings;

  /// No description provided for @payRentTitle.
  ///
  /// In en, this message translates to:
  /// **'Who landed where?'**
  String get payRentTitle;

  /// No description provided for @payer.
  ///
  /// In en, this message translates to:
  /// **'Payer'**
  String get payer;

  /// No description provided for @property.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get property;

  /// No description provided for @diceTotal.
  ///
  /// In en, this message translates to:
  /// **'Dice total'**
  String get diceTotal;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payAmount(Object amount);

  /// No description provided for @pickDeed.
  ///
  /// In en, this message translates to:
  /// **'Pick a deed'**
  String get pickDeed;

  /// No description provided for @noRentableDeeds.
  ///
  /// In en, this message translates to:
  /// **'Nobody owns anything yet.'**
  String get noRentableDeeds;

  /// No description provided for @buyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a deed'**
  String get buyTitle;

  /// No description provided for @buyFor.
  ///
  /// In en, this message translates to:
  /// **'Buy · {amount}'**
  String buyFor(Object amount);

  /// No description provided for @auction.
  ///
  /// In en, this message translates to:
  /// **'Auction'**
  String get auction;

  /// No description provided for @auctionTitle.
  ///
  /// In en, this message translates to:
  /// **'Auction · {property}'**
  String auctionTitle(Object property);

  /// No description provided for @highBid.
  ///
  /// In en, this message translates to:
  /// **'High bid'**
  String get highBid;

  /// No description provided for @noBids.
  ///
  /// In en, this message translates to:
  /// **'No bids yet'**
  String get noBids;

  /// No description provided for @sellTo.
  ///
  /// In en, this message translates to:
  /// **'Sell to {name} · {amount}'**
  String sellTo(Object name, Object amount);

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{s}s'**
  String timeLeft(int s);

  /// No description provided for @allSold.
  ///
  /// In en, this message translates to:
  /// **'Every deed is owned.'**
  String get allSold;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More moves'**
  String get moreTitle;

  /// No description provided for @payTax.
  ///
  /// In en, this message translates to:
  /// **'Pay tax or fine'**
  String get payTax;

  /// No description provided for @incomeTax.
  ///
  /// In en, this message translates to:
  /// **'Income tax'**
  String get incomeTax;

  /// No description provided for @luxuryTax.
  ///
  /// In en, this message translates to:
  /// **'Luxury tax'**
  String get luxuryTax;

  /// No description provided for @otherAmount.
  ///
  /// In en, this message translates to:
  /// **'Other amount'**
  String get otherAmount;

  /// No description provided for @receiveBank.
  ///
  /// In en, this message translates to:
  /// **'Collect from the bank'**
  String get receiveBank;

  /// No description provided for @payPlayer.
  ///
  /// In en, this message translates to:
  /// **'Pay another player'**
  String get payPlayer;

  /// No description provided for @claimPot.
  ///
  /// In en, this message translates to:
  /// **'Claim the pot · {amount}'**
  String claimPot(Object amount);

  /// No description provided for @goExact.
  ///
  /// In en, this message translates to:
  /// **'Landed exactly on GO'**
  String get goExact;

  /// No description provided for @sendJail.
  ///
  /// In en, this message translates to:
  /// **'Go to jail'**
  String get sendJail;

  /// No description provided for @leaveJailPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} to leave jail'**
  String leaveJailPay(Object amount);

  /// No description provided for @useJailCard.
  ///
  /// In en, this message translates to:
  /// **'Use a jail card'**
  String get useJailCard;

  /// No description provided for @gainJailCard.
  ///
  /// In en, this message translates to:
  /// **'Got a jail card'**
  String get gainJailCard;

  /// No description provided for @declareBankruptcy.
  ///
  /// In en, this message translates to:
  /// **'Declare bankruptcy'**
  String get declareBankruptcy;

  /// No description provided for @bankruptTo.
  ///
  /// In en, this message translates to:
  /// **'Who is owed?'**
  String get bankruptTo;

  /// No description provided for @theBank.
  ///
  /// In en, this message translates to:
  /// **'The bank'**
  String get theBank;

  /// No description provided for @bankruptConfirm.
  ///
  /// In en, this message translates to:
  /// **'{name} hands over every deed and coin. Only Undo can reverse it.'**
  String bankruptConfirm(Object name);

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @mortgaged.
  ///
  /// In en, this message translates to:
  /// **'Mortgaged'**
  String get mortgaged;

  /// No description provided for @unowned.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get unowned;

  /// No description provided for @rentNow.
  ///
  /// In en, this message translates to:
  /// **'Rent now {amount}'**
  String rentNow(Object amount);

  /// No description provided for @rentBlocked.
  ///
  /// In en, this message translates to:
  /// **'Paperwork until round {round}'**
  String rentBlocked(int round);

  /// No description provided for @rentBase.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get rentBase;

  /// No description provided for @rentHouses.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 house} other{{n} houses}}'**
  String rentHouses(int n);

  /// No description provided for @rentHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get rentHotel;

  /// No description provided for @houseCost.
  ///
  /// In en, this message translates to:
  /// **'Each house {amount}'**
  String houseCost(Object amount);

  /// No description provided for @mortgageValue.
  ///
  /// In en, this message translates to:
  /// **'Mortgage {amount}'**
  String mortgageValue(Object amount);

  /// No description provided for @deedMortgage.
  ///
  /// In en, this message translates to:
  /// **'Mortgage · +{amount}'**
  String deedMortgage(Object amount);

  /// No description provided for @deedUnmortgage.
  ///
  /// In en, this message translates to:
  /// **'Lift mortgage · −{amount}'**
  String deedUnmortgage(Object amount);

  /// No description provided for @deedBuild.
  ///
  /// In en, this message translates to:
  /// **'Build · −{amount}'**
  String deedBuild(Object amount);

  /// No description provided for @deedSell.
  ///
  /// In en, this message translates to:
  /// **'Sell building · +{amount}'**
  String deedSell(Object amount);

  /// No description provided for @deedFaraFactura.
  ///
  /// In en, this message translates to:
  /// **'Fără factură · −{amount}'**
  String deedFaraFactura(Object amount);

  /// No description provided for @faraFacturaHint.
  ///
  /// In en, this message translates to:
  /// **'25% off, no receipt. ANAF risk +15%.'**
  String get faraFacturaHint;

  /// No description provided for @utilOne.
  ///
  /// In en, this message translates to:
  /// **'One utility: dice × 4'**
  String get utilOne;

  /// No description provided for @utilBoth.
  ///
  /// In en, this message translates to:
  /// **'Both utilities: dice × 10'**
  String get utilBoth;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get filterBank;

  /// No description provided for @tradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get tradeTitle;

  /// No description provided for @tradeGives.
  ///
  /// In en, this message translates to:
  /// **'{name} gives'**
  String tradeGives(Object name);

  /// No description provided for @tradeExecute.
  ///
  /// In en, this message translates to:
  /// **'Swap everything'**
  String get tradeExecute;

  /// No description provided for @tradeDone.
  ///
  /// In en, this message translates to:
  /// **'Trade printed'**
  String get tradeDone;

  /// No description provided for @tradeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick what each side hands over.'**
  String get tradeEmpty;

  /// No description provided for @jailCards.
  ///
  /// In en, this message translates to:
  /// **'Jail cards'**
  String get jailCards;

  /// No description provided for @roSection.
  ///
  /// In en, this message translates to:
  /// **'Shady business'**
  String get roSection;

  /// No description provided for @camatar.
  ///
  /// In en, this message translates to:
  /// **'Cămătar'**
  String get camatar;

  /// No description provided for @camatarDesc.
  ///
  /// In en, this message translates to:
  /// **'15% a round, no questions asked. Miss two payments and the boys take your cheapest street.'**
  String get camatarDesc;

  /// No description provided for @camatarCap.
  ///
  /// In en, this message translates to:
  /// **'Max today {amount}'**
  String camatarCap(Object amount);

  /// No description provided for @borrow.
  ///
  /// In en, this message translates to:
  /// **'Borrow {amount}'**
  String borrow(Object amount);

  /// No description provided for @repay.
  ///
  /// In en, this message translates to:
  /// **'Repay'**
  String get repay;

  /// No description provided for @repayAmount.
  ///
  /// In en, this message translates to:
  /// **'Repay {amount}'**
  String repayAmount(Object amount);

  /// No description provided for @loanOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} · {rate}%/round'**
  String loanOwes(Object amount, int rate);

  /// No description provided for @playerLoan.
  ///
  /// In en, this message translates to:
  /// **'Player loan'**
  String get playerLoan;

  /// No description provided for @lender.
  ///
  /// In en, this message translates to:
  /// **'Lender'**
  String get lender;

  /// No description provided for @borrower.
  ///
  /// In en, this message translates to:
  /// **'Borrower'**
  String get borrower;

  /// No description provided for @ratePerRound.
  ///
  /// In en, this message translates to:
  /// **'Interest per round (%)'**
  String get ratePerRound;

  /// No description provided for @lend.
  ///
  /// In en, this message translates to:
  /// **'Lend {amount}'**
  String lend(Object amount);

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @ciordeala.
  ///
  /// In en, this message translates to:
  /// **'Ciordeală'**
  String get ciordeala;

  /// No description provided for @ciordealaDesc.
  ///
  /// In en, this message translates to:
  /// **'45% to lift 12% of their cash (max 250). Get caught and you pay them.'**
  String get ciordealaDesc;

  /// No description provided for @victim.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get victim;

  /// No description provided for @attempt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get attempt;

  /// No description provided for @cooldown.
  ///
  /// In en, this message translates to:
  /// **'Hands still shaking, {n} more rounds'**
  String cooldown(int n);

  /// No description provided for @shielded.
  ///
  /// In en, this message translates to:
  /// **'Watching their pockets'**
  String get shielded;

  /// No description provided for @stoleOk.
  ///
  /// In en, this message translates to:
  /// **'Clean lift! {amount} from {name}.'**
  String stoleOk(Object amount, Object name);

  /// No description provided for @stoleFail.
  ///
  /// In en, this message translates to:
  /// **'Caught red-handed! You pay {name} {amount}.'**
  String stoleFail(Object name, Object amount);

  /// No description provided for @pacanele.
  ///
  /// In en, this message translates to:
  /// **'Păcănele'**
  String get pacanele;

  /// No description provided for @pacaneleDesc.
  ///
  /// In en, this message translates to:
  /// **'57% lose · 40% double · 3% JACKPOT ×4. One spin a turn.'**
  String get pacaneleDesc;

  /// No description provided for @bet.
  ///
  /// In en, this message translates to:
  /// **'Bet'**
  String get bet;

  /// No description provided for @spin.
  ///
  /// In en, this message translates to:
  /// **'Spin · {amount}'**
  String spin(Object amount);

  /// No description provided for @maxBet.
  ///
  /// In en, this message translates to:
  /// **'Max bet {amount}'**
  String maxBet(Object amount);

  /// No description provided for @slotLose.
  ///
  /// In en, this message translates to:
  /// **'The machine thanks you for your contribution. −{amount}'**
  String slotLose(Object amount);

  /// No description provided for @slotWin.
  ///
  /// In en, this message translates to:
  /// **'DUBLU! +{amount}'**
  String slotWin(Object amount);

  /// No description provided for @slotJackpot.
  ///
  /// In en, this message translates to:
  /// **'JACKPOT!!! +{amount}. Nobody tell ANAF.'**
  String slotJackpot(Object amount);

  /// No description provided for @taxPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} pocketed {rent} in rent'**
  String taxPromptTitle(Object name, Object rent);

  /// No description provided for @taxPromptBody.
  ///
  /// In en, this message translates to:
  /// **'ANAF wants its cut: {tax}. Declare like a model citizen… or not?'**
  String taxPromptBody(Object tax);

  /// No description provided for @declare.
  ///
  /// In en, this message translates to:
  /// **'Declare · pay {tax}'**
  String declare(Object tax);

  /// No description provided for @evade.
  ///
  /// In en, this message translates to:
  /// **'Evade · risk +10%'**
  String get evade;

  /// No description provided for @auditTitle.
  ///
  /// In en, this message translates to:
  /// **'ANAF IS AT THE DOOR'**
  String get auditTitle;

  /// No description provided for @auditBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, they found {evaded} you \"forgot\" to declare. Fine: {fine}.'**
  String auditBody(Object name, Object evaded, Object fine);

  /// No description provided for @payFine.
  ///
  /// In en, this message translates to:
  /// **'Pay the fine · {fine}'**
  String payFine(Object fine);

  /// No description provided for @bribe.
  ///
  /// In en, this message translates to:
  /// **'Șpagă · {cost} · {chance}% odds'**
  String bribe(Object cost, int chance);

  /// No description provided for @bribeHint.
  ///
  /// In en, this message translates to:
  /// **'Fail and you pay both, then go to jail.'**
  String get bribeHint;

  /// No description provided for @auditCleanTitle.
  ///
  /// In en, this message translates to:
  /// **'ANAF audit: clean'**
  String get auditCleanTitle;

  /// No description provided for @auditCleanBody.
  ///
  /// In en, this message translates to:
  /// **'They went through everything {name} owns and found nothing. Suspicious. Risk back to 5%.'**
  String auditCleanBody(Object name);

  /// No description provided for @dosarTitle.
  ///
  /// In en, this message translates to:
  /// **'Dosar cu șină!'**
  String get dosarTitle;

  /// No description provided for @dosarBody.
  ///
  /// In en, this message translates to:
  /// **'The file for {property} is missing a stamp. Pay {fee}, or it collects no rent for a full round.'**
  String dosarBody(Object property, Object fee);

  /// No description provided for @payStamp.
  ///
  /// In en, this message translates to:
  /// **'Pay the stamp · {fee}'**
  String payStamp(Object fee);

  /// No description provided for @waitRound.
  ///
  /// In en, this message translates to:
  /// **'Wait it out'**
  String get waitRound;

  /// No description provided for @macroInflation.
  ///
  /// In en, this message translates to:
  /// **'Inflation'**
  String get macroInflation;

  /// No description provided for @macroInflationBody.
  ///
  /// In en, this message translates to:
  /// **'Prices up 20%. GO pays more, fines and taxes cost more. Two rounds.'**
  String get macroInflationBody;

  /// No description provided for @macroRateHike.
  ///
  /// In en, this message translates to:
  /// **'ROBOR goes brrr'**
  String get macroRateHike;

  /// No description provided for @macroRateHikeBody.
  ///
  /// In en, this message translates to:
  /// **'Interest on every loan doubles. Two rounds.'**
  String get macroRateHikeBody;

  /// No description provided for @macroBlackFriday.
  ///
  /// In en, this message translates to:
  /// **'Black Friday'**
  String get macroBlackFriday;

  /// No description provided for @macroBlackFridayBody.
  ///
  /// In en, this message translates to:
  /// **'The next property bought is 15% off. First come, first served.'**
  String get macroBlackFridayBody;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @errInsufficientCash.
  ///
  /// In en, this message translates to:
  /// **'Not enough cash.'**
  String get errInsufficientCash;

  /// No description provided for @errInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get errInvalidAmount;

  /// No description provided for @errSamePlayer.
  ///
  /// In en, this message translates to:
  /// **'Pick two different players.'**
  String get errSamePlayer;

  /// No description provided for @errPlayerBankrupt.
  ///
  /// In en, this message translates to:
  /// **'That player is bankrupt.'**
  String get errPlayerBankrupt;

  /// No description provided for @errAlreadyOwned.
  ///
  /// In en, this message translates to:
  /// **'Someone already owns that.'**
  String get errAlreadyOwned;

  /// No description provided for @errNotOwner.
  ///
  /// In en, this message translates to:
  /// **'That deed belongs to someone else.'**
  String get errNotOwner;

  /// No description provided for @errNotStreet.
  ///
  /// In en, this message translates to:
  /// **'Only streets take buildings.'**
  String get errNotStreet;

  /// No description provided for @errIncompleteSet.
  ///
  /// In en, this message translates to:
  /// **'Own the whole colour set first.'**
  String get errIncompleteSet;

  /// No description provided for @errGroupMortgaged.
  ///
  /// In en, this message translates to:
  /// **'Lift the mortgages in this set first.'**
  String get errGroupMortgaged;

  /// No description provided for @errUnevenBuilding.
  ///
  /// In en, this message translates to:
  /// **'Build evenly across the set.'**
  String get errUnevenBuilding;

  /// No description provided for @errMaxBuildings.
  ///
  /// In en, this message translates to:
  /// **'Already has a hotel.'**
  String get errMaxBuildings;

  /// No description provided for @errNoBuildings.
  ///
  /// In en, this message translates to:
  /// **'Nothing to sell here.'**
  String get errNoBuildings;

  /// No description provided for @errGroupHasBuildings.
  ///
  /// In en, this message translates to:
  /// **'Sell the buildings in this set first.'**
  String get errGroupHasBuildings;

  /// No description provided for @errAlreadyMortgaged.
  ///
  /// In en, this message translates to:
  /// **'Already mortgaged.'**
  String get errAlreadyMortgaged;

  /// No description provided for @errNotMortgaged.
  ///
  /// In en, this message translates to:
  /// **'Not mortgaged.'**
  String get errNotMortgaged;

  /// No description provided for @errDiceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the dice total (2–12).'**
  String get errDiceRequired;

  /// No description provided for @errTradeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The trade is empty.'**
  String get errTradeInvalid;

  /// No description provided for @errNotRomanian.
  ///
  /// In en, this message translates to:
  /// **'Only in Mod Românesc.'**
  String get errNotRomanian;

  /// No description provided for @errPromptMissing.
  ///
  /// In en, this message translates to:
  /// **'That decision was already made.'**
  String get errPromptMissing;

  /// No description provided for @errNoJailCard.
  ///
  /// In en, this message translates to:
  /// **'No jail card to use.'**
  String get errNoJailCard;

  /// No description provided for @errNotInJail.
  ///
  /// In en, this message translates to:
  /// **'Not in jail.'**
  String get errNotInJail;

  /// No description provided for @errLoanAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'Pay off the cămătar before borrowing again.'**
  String get errLoanAlreadyActive;

  /// No description provided for @errLoanOverCap.
  ///
  /// In en, this message translates to:
  /// **'The cămătar won\'t lend that much.'**
  String get errLoanOverCap;

  /// No description provided for @errGamblingWithLoan.
  ///
  /// In en, this message translates to:
  /// **'No gambling on borrowed money.'**
  String get errGamblingWithLoan;

  /// No description provided for @errGamblingTooPoor.
  ///
  /// In en, this message translates to:
  /// **'Need at least 100 cash to play.'**
  String get errGamblingTooPoor;

  /// No description provided for @errAlreadySpun.
  ///
  /// In en, this message translates to:
  /// **'One spin a turn.'**
  String get errAlreadySpun;

  /// No description provided for @errBetTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Bet over the limit.'**
  String get errBetTooHigh;

  /// No description provided for @errThiefCooldown.
  ///
  /// In en, this message translates to:
  /// **'Lay low for a few rounds.'**
  String get errThiefCooldown;

  /// No description provided for @errVictimShielded.
  ///
  /// In en, this message translates to:
  /// **'They\'re watching their pockets.'**
  String get errVictimShielded;

  /// No description provided for @lgGameStarted.
  ///
  /// In en, this message translates to:
  /// **'Passbook opened'**
  String get lgGameStarted;

  /// No description provided for @lgGo.
  ///
  /// In en, this message translates to:
  /// **'{name} passed GO'**
  String lgGo(Object name);

  /// No description provided for @lgGoExact.
  ///
  /// In en, this message translates to:
  /// **'{name} landed on GO'**
  String lgGoExact(Object name);

  /// No description provided for @lgRent.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} · {property}'**
  String lgRent(Object from, Object to, Object property);

  /// No description provided for @lgPurchase.
  ///
  /// In en, this message translates to:
  /// **'{name} bought {property}'**
  String lgPurchase(Object name, Object property);

  /// No description provided for @lgAuction.
  ///
  /// In en, this message translates to:
  /// **'{name} won {property} at auction'**
  String lgAuction(Object name, Object property);

  /// No description provided for @lgBuildHouse.
  ///
  /// In en, this message translates to:
  /// **'{name} built on {property}'**
  String lgBuildHouse(Object name, Object property);

  /// No description provided for @lgBuildHotel.
  ///
  /// In en, this message translates to:
  /// **'{name} put a hotel on {property}'**
  String lgBuildHotel(Object name, Object property);

  /// No description provided for @lgSell.
  ///
  /// In en, this message translates to:
  /// **'{name} sold a building on {property}'**
  String lgSell(Object name, Object property);

  /// No description provided for @lgMortgage.
  ///
  /// In en, this message translates to:
  /// **'{name} mortgaged {property}'**
  String lgMortgage(Object name, Object property);

  /// No description provided for @lgUnmortgage.
  ///
  /// In en, this message translates to:
  /// **'{name} lifted the mortgage on {property}'**
  String lgUnmortgage(Object name, Object property);

  /// No description provided for @lgTransfer.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String lgTransfer(Object from, Object to);

  /// No description provided for @lgBankPayout.
  ///
  /// In en, this message translates to:
  /// **'Bank → {name}'**
  String lgBankPayout(Object name);

  /// No description provided for @lgBankPayment.
  ///
  /// In en, this message translates to:
  /// **'{name} → Bank'**
  String lgBankPayment(Object name);

  /// No description provided for @lgTax.
  ///
  /// In en, this message translates to:
  /// **'{name} paid a tax'**
  String lgTax(Object name);

  /// No description provided for @lgPotClaim.
  ///
  /// In en, this message translates to:
  /// **'{name} claimed the pot'**
  String lgPotClaim(Object name);

  /// No description provided for @lgTrade.
  ///
  /// In en, this message translates to:
  /// **'{a} ⇄ {b} trade'**
  String lgTrade(Object a, Object b);

  /// No description provided for @lgJailIn.
  ///
  /// In en, this message translates to:
  /// **'{name} went to jail'**
  String lgJailIn(Object name);

  /// No description provided for @lgJailOut.
  ///
  /// In en, this message translates to:
  /// **'{name} paid out of jail'**
  String lgJailOut(Object name);

  /// No description provided for @lgJailCardGained.
  ///
  /// In en, this message translates to:
  /// **'{name} got a jail card'**
  String lgJailCardGained(Object name);

  /// No description provided for @lgJailCardUsed.
  ///
  /// In en, this message translates to:
  /// **'{name} used a jail card'**
  String lgJailCardUsed(Object name);

  /// No description provided for @lgBankruptcy.
  ///
  /// In en, this message translates to:
  /// **'{name} went bankrupt'**
  String lgBankruptcy(Object name);

  /// No description provided for @lgTaxDeclared.
  ///
  /// In en, this message translates to:
  /// **'{name} declared rent tax'**
  String lgTaxDeclared(Object name);

  /// No description provided for @lgTaxEvaded.
  ///
  /// In en, this message translates to:
  /// **'{name} dodged rent tax'**
  String lgTaxEvaded(Object name);

  /// No description provided for @lgFaraFactura.
  ///
  /// In en, this message translates to:
  /// **'{name} built fără factură'**
  String lgFaraFactura(Object name);

  /// No description provided for @lgAuditClean.
  ///
  /// In en, this message translates to:
  /// **'ANAF audited {name}: clean'**
  String lgAuditClean(Object name);

  /// No description provided for @lgAuditFine.
  ///
  /// In en, this message translates to:
  /// **'{name} paid the ANAF fine'**
  String lgAuditFine(Object name);

  /// No description provided for @lgBribeOk.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s șpagă worked'**
  String lgBribeOk(Object name);

  /// No description provided for @lgBribeFail.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s șpagă failed'**
  String lgBribeFail(Object name);

  /// No description provided for @lgCamatar.
  ///
  /// In en, this message translates to:
  /// **'{name} borrowed from the cămătar'**
  String lgCamatar(Object name);

  /// No description provided for @lgInterest.
  ///
  /// In en, this message translates to:
  /// **'{name} paid loan interest'**
  String lgInterest(Object name);

  /// No description provided for @lgMissed.
  ///
  /// In en, this message translates to:
  /// **'{name} missed a loan payment'**
  String lgMissed(Object name);

  /// No description provided for @lgSeizure.
  ///
  /// In en, this message translates to:
  /// **'The cămătar seized {property}'**
  String lgSeizure(Object property);

  /// No description provided for @lgRepaid.
  ///
  /// In en, this message translates to:
  /// **'{name} repaid a loan'**
  String lgRepaid(Object name);

  /// No description provided for @lgP2p.
  ///
  /// In en, this message translates to:
  /// **'{from} lent to {to}'**
  String lgP2p(Object from, Object to);

  /// No description provided for @lgPickOk.
  ///
  /// In en, this message translates to:
  /// **'{thief} pickpocketed {victim}'**
  String lgPickOk(Object thief, Object victim);

  /// No description provided for @lgPickFail.
  ///
  /// In en, this message translates to:
  /// **'{thief} got caught by {victim}'**
  String lgPickFail(Object thief, Object victim);

  /// No description provided for @lgSlot.
  ///
  /// In en, this message translates to:
  /// **'{name} spun the păcănele'**
  String lgSlot(Object name);

  /// No description provided for @lgDosarStamp.
  ///
  /// In en, this message translates to:
  /// **'{name} paid the dosar stamp'**
  String lgDosarStamp(Object name);

  /// No description provided for @lgDosarWait.
  ///
  /// In en, this message translates to:
  /// **'{property} waits on paperwork'**
  String lgDosarWait(Object property);

  /// No description provided for @lgMacro.
  ///
  /// In en, this message translates to:
  /// **'Macro event: {event}'**
  String lgMacro(Object event);

  /// No description provided for @prBase.
  ///
  /// In en, this message translates to:
  /// **'base rent'**
  String get prBase;

  /// No description provided for @prFullSet.
  ///
  /// In en, this message translates to:
  /// **'2× full set · base {base}'**
  String prFullSet(Object base);

  /// No description provided for @prHouses.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 house} other{{n} houses}}'**
  String prHouses(int n);

  /// No description provided for @prHotel.
  ///
  /// In en, this message translates to:
  /// **'hotel'**
  String get prHotel;

  /// No description provided for @prRailroads.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 railroad} other{{n} railroads}}'**
  String prRailroads(int n);

  /// No description provided for @prUtility.
  ///
  /// In en, this message translates to:
  /// **'dice {dice} × {mult}'**
  String prUtility(int dice, int mult);

  /// No description provided for @prMortgaged.
  ///
  /// In en, this message translates to:
  /// **'mortgaged · no rent'**
  String get prMortgaged;

  /// No description provided for @prJail.
  ///
  /// In en, this message translates to:
  /// **'owner in jail · no rent'**
  String get prJail;

  /// No description provided for @prDosar.
  ///
  /// In en, this message translates to:
  /// **'paperwork pending · no rent'**
  String get prDosar;

  /// No description provided for @prUnmortgage.
  ///
  /// In en, this message translates to:
  /// **'{value} + 10% interest'**
  String prUnmortgage(Object value);

  /// No description provided for @prDiscount.
  ///
  /// In en, this message translates to:
  /// **'Black Friday · list {list}'**
  String prDiscount(Object list);

  /// No description provided for @prRisk.
  ///
  /// In en, this message translates to:
  /// **'ANAF risk now {risk}%'**
  String prRisk(int risk);

  /// No description provided for @prFine.
  ///
  /// In en, this message translates to:
  /// **'hidden {evaded} × 2 + 100'**
  String prFine(Object evaded);

  /// No description provided for @prBribeOk.
  ///
  /// In en, this message translates to:
  /// **'{chance}% odds · fine {fine} waived'**
  String prBribeOk(int chance, Object fine);

  /// No description provided for @prBribeFail.
  ///
  /// In en, this message translates to:
  /// **'bribe {bribe} + fine {fine} · off to jail'**
  String prBribeFail(Object bribe, Object fine);

  /// No description provided for @prBet.
  ///
  /// In en, this message translates to:
  /// **'bet {bet}'**
  String prBet(Object bet);

  /// No description provided for @prRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}% per round'**
  String prRate(int rate);

  /// No description provided for @prMissed.
  ///
  /// In en, this message translates to:
  /// **'{rate}% compounded · miss #{n}'**
  String prMissed(int rate, int n);

  /// No description provided for @prLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String prLeft(Object amount);

  /// No description provided for @prPaidOff.
  ///
  /// In en, this message translates to:
  /// **'paid off'**
  String get prPaidOff;

  /// No description provided for @prBuildings.
  ///
  /// In en, this message translates to:
  /// **'buildings sold for {amount}'**
  String prBuildings(Object amount);

  /// No description provided for @prUntil.
  ///
  /// In en, this message translates to:
  /// **'no rent through round {round}'**
  String prUntil(int round);

  /// No description provided for @prTaxBase.
  ///
  /// In en, this message translates to:
  /// **'base {base} + inflation'**
  String prTaxBase(Object base);

  /// No description provided for @prOnRent.
  ///
  /// In en, this message translates to:
  /// **'15% of {rent}'**
  String prOnRent(Object rent);

  /// No description provided for @prTrade.
  ///
  /// In en, this message translates to:
  /// **'{a} ⇄ {b}'**
  String prTrade(Object a, Object b);

  /// No description provided for @grpBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get grpBrown;

  /// No description provided for @grpLightBlue.
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get grpLightBlue;

  /// No description provided for @grpPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get grpPink;

  /// No description provided for @grpOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get grpOrange;

  /// No description provided for @grpRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get grpRed;

  /// No description provided for @grpYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get grpYellow;

  /// No description provided for @grpGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get grpGreen;

  /// No description provided for @grpDarkBlue.
  ///
  /// In en, this message translates to:
  /// **'Dark blue'**
  String get grpDarkBlue;

  /// No description provided for @grpRailroad.
  ///
  /// In en, this message translates to:
  /// **'Railroads'**
  String get grpRailroad;

  /// No description provided for @grpUtility.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get grpUtility;

  /// No description provided for @stampPaid.
  ///
  /// In en, this message translates to:
  /// **'PLĂTIT'**
  String get stampPaid;

  /// No description provided for @stampIn.
  ///
  /// In en, this message translates to:
  /// **'ÎNCASAT'**
  String get stampIn;

  /// No description provided for @stampAnaf.
  ///
  /// In en, this message translates to:
  /// **'ANAF'**
  String get stampAnaf;

  /// No description provided for @stampStorno.
  ///
  /// In en, this message translates to:
  /// **'STORNO'**
  String get stampStorno;

  /// No description provided for @stampSeized.
  ///
  /// In en, this message translates to:
  /// **'SECHESTRU'**
  String get stampSeized;

  /// No description provided for @stampDosar.
  ///
  /// In en, this message translates to:
  /// **'DOSAR'**
  String get stampDosar;

  /// No description provided for @prHid.
  ///
  /// In en, this message translates to:
  /// **'hid {amount} · ANAF risk now {risk}%'**
  String prHid(Object amount, int risk);

  /// No description provided for @prFaraFactura.
  ///
  /// In en, this message translates to:
  /// **'no receipt · saved {saved} · ANAF risk now {risk}%'**
  String prFaraFactura(Object saved, int risk);

  /// No description provided for @faultOffline.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the host. Wait for the link to come back.'**
  String get faultOffline;

  /// No description provided for @faultTimeout.
  ///
  /// In en, this message translates to:
  /// **'The host didn\'t answer in time. Try again.'**
  String get faultTimeout;

  /// No description provided for @faultMalformed.
  ///
  /// In en, this message translates to:
  /// **'The host couldn\'t read that move.'**
  String get faultMalformed;

  /// No description provided for @faultUnknownCommand.
  ///
  /// In en, this message translates to:
  /// **'The host runs an older Carnet that can\'t do that yet.'**
  String get faultUnknownCommand;

  /// No description provided for @faultForbidden.
  ///
  /// In en, this message translates to:
  /// **'That decision belongs to another phone.'**
  String get faultForbidden;

  /// No description provided for @faultFailed.
  ///
  /// In en, this message translates to:
  /// **'The host refused that move.'**
  String get faultFailed;

  /// No description provided for @joinUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Nothing answered at that address. Check you\'re on the same Wi-Fi.'**
  String get joinUnreachable;

  /// No description provided for @joinTimeout.
  ///
  /// In en, this message translates to:
  /// **'The host didn\'t say hello. Try again.'**
  String get joinTimeout;

  /// No description provided for @joinBadRoom.
  ///
  /// In en, this message translates to:
  /// **'Wrong room code.'**
  String get joinBadRoom;

  /// No description provided for @joinProtocol.
  ///
  /// In en, this message translates to:
  /// **'That host runs a different Carnet version. Update both phones.'**
  String get joinProtocol;

  /// No description provided for @joinKicked.
  ///
  /// In en, this message translates to:
  /// **'The host removed this phone from the table.'**
  String get joinKicked;

  /// No description provided for @joinHostClosed.
  ///
  /// In en, this message translates to:
  /// **'The host closed the table.'**
  String get joinHostClosed;

  /// No description provided for @playTogether.
  ///
  /// In en, this message translates to:
  /// **'Play together'**
  String get playTogether;

  /// No description provided for @playTogetherIntro.
  ///
  /// In en, this message translates to:
  /// **'One phone keeps the bank; the others join on the same Wi-Fi. Each phone can sit as one player and keep its ANAF secrets to itself.'**
  String get playTogetherIntro;

  /// No description provided for @playTogetherSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone on the same Wi-Fi can follow the game on their own phone.'**
  String get playTogetherSetupHint;

  /// No description provided for @startAndHost.
  ///
  /// In en, this message translates to:
  /// **'Start and open to Wi-Fi'**
  String get startAndHost;

  /// No description provided for @hostSection.
  ///
  /// In en, this message translates to:
  /// **'Host this table'**
  String get hostSection;

  /// No description provided for @hostStart.
  ///
  /// In en, this message translates to:
  /// **'Open the table'**
  String get hostStart;

  /// No description provided for @hostStop.
  ///
  /// In en, this message translates to:
  /// **'Close the table'**
  String get hostStop;

  /// No description provided for @hostNeedsGame.
  ///
  /// In en, this message translates to:
  /// **'Start a game first, then open it to the table from the game menu.'**
  String get hostNeedsGame;

  /// No description provided for @hostFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the table on this network.'**
  String get hostFailed;

  /// No description provided for @hostAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hostAddress;

  /// No description provided for @hostNoAddress.
  ///
  /// In en, this message translates to:
  /// **'No Wi-Fi address found. Connect to Wi-Fi, then close and reopen the table.'**
  String get hostNoAddress;

  /// No description provided for @roomCode.
  ///
  /// In en, this message translates to:
  /// **'Room code'**
  String get roomCode;

  /// No description provided for @roomCodeHint.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get roomCodeHint;

  /// No description provided for @devicesHeader.
  ///
  /// In en, this message translates to:
  /// **'Phones at the table'**
  String get devicesHeader;

  /// No description provided for @noDevices.
  ///
  /// In en, this message translates to:
  /// **'No phones yet. Others join with the address and code above.'**
  String get noDevices;

  /// No description provided for @deviceWatching.
  ///
  /// In en, this message translates to:
  /// **'watching'**
  String get deviceWatching;

  /// No description provided for @deviceOffline.
  ///
  /// In en, this message translates to:
  /// **'offline'**
  String get deviceOffline;

  /// No description provided for @kickDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String kickDevice(String name);

  /// No description provided for @thisDevicePlays.
  ///
  /// In en, this message translates to:
  /// **'This phone plays as'**
  String get thisDevicePlays;

  /// No description provided for @wholeTable.
  ///
  /// In en, this message translates to:
  /// **'The whole table'**
  String get wholeTable;

  /// No description provided for @justWatching.
  ///
  /// In en, this message translates to:
  /// **'Just watching'**
  String get justWatching;

  /// No description provided for @seatTaken.
  ///
  /// In en, this message translates to:
  /// **'Another phone already sits there.'**
  String get seatTaken;

  /// No description provided for @joinSection.
  ///
  /// In en, this message translates to:
  /// **'Join a table'**
  String get joinSection;

  /// No description provided for @nearbyTables.
  ///
  /// In en, this message translates to:
  /// **'Tables nearby'**
  String get nearbyTables;

  /// No description provided for @searchingTables.
  ///
  /// In en, this message translates to:
  /// **'Looking for tables on this Wi-Fi…'**
  String get searchingTables;

  /// No description provided for @hostAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Host address'**
  String get hostAddressLabel;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @joining.
  ///
  /// In en, this message translates to:
  /// **'Joining…'**
  String get joining;

  /// No description provided for @badAddress.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an address, e.g. 192.168.1.20:47474.'**
  String get badAddress;

  /// No description provided for @badCode.
  ///
  /// In en, this message translates to:
  /// **'The room code has 4 digits.'**
  String get badCode;

  /// No description provided for @webJoinOnly.
  ///
  /// In en, this message translates to:
  /// **'A browser can join a table but can\'t host one. If this page is on https, the browser may block the connection; use the app instead.'**
  String get webJoinOnly;

  /// No description provided for @joinedTo.
  ///
  /// In en, this message translates to:
  /// **'Host {address}'**
  String joinedTo(String address);

  /// No description provided for @pickSeat.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get pickSeat;

  /// No description provided for @leaveTable.
  ///
  /// In en, this message translates to:
  /// **'Leave the table'**
  String get leaveTable;

  /// No description provided for @goToTable.
  ///
  /// In en, this message translates to:
  /// **'Go to the table'**
  String get goToTable;

  /// No description provided for @netHosting.
  ///
  /// In en, this message translates to:
  /// **'Host · {count, plural, =0{no phones} =1{1 phone} other{{count} phones}}'**
  String netHosting(int count);

  /// No description provided for @netConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get netConnected;

  /// No description provided for @netConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get netConnecting;

  /// No description provided for @netReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get netReconnecting;

  /// No description provided for @netDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get netDisconnected;

  /// No description provided for @undoHostOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the host can undo'**
  String get undoHostOnly;

  /// No description provided for @lgTaxSealed.
  ///
  /// In en, this message translates to:
  /// **'{name} settled the rent tax in private'**
  String lgTaxSealed(String name);

  /// No description provided for @classicNames.
  ///
  /// In en, this message translates to:
  /// **'Classic street names'**
  String get classicNames;

  /// No description provided for @classicNamesDesc.
  ///
  /// In en, this message translates to:
  /// **'Show the US street names printed on the classic board, to match yours. Same prices and rents either way.'**
  String get classicNamesDesc;

  /// No description provided for @plusTitle.
  ///
  /// In en, this message translates to:
  /// **'Carnet Plus'**
  String get plusTitle;

  /// No description provided for @plusPitch.
  ///
  /// In en, this message translates to:
  /// **'Mod Românesc, for good. One payment. No subscription, no ads.'**
  String get plusPitch;

  /// No description provided for @plusPerkRules.
  ///
  /// In en, this message translates to:
  /// **'Every Mod Românesc rule: the 15% rent tax you can dodge, ANAF audits, șpagă, cămătari, păcănele, the dosar cu șină and ROBOR.'**
  String get plusPerkRules;

  /// No description provided for @plusPerkTable.
  ///
  /// In en, this message translates to:
  /// **'Only the host needs it. Everyone who joins over Wi-Fi plays Mod Românesc too.'**
  String get plusPerkTable;

  /// No description provided for @plusPerkVanilla.
  ///
  /// In en, this message translates to:
  /// **'Vanilla Mode stays free, with everything in it.'**
  String get plusPerkVanilla;

  /// No description provided for @plusBuy.
  ///
  /// In en, this message translates to:
  /// **'Unlock for {price}'**
  String plusBuy(String price);

  /// No description provided for @plusBuyNoPrice.
  ///
  /// In en, this message translates to:
  /// **'Unlock Carnet Plus'**
  String get plusBuyNoPrice;

  /// No description provided for @plusRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get plusRestore;

  /// No description provided for @plusOwned.
  ///
  /// In en, this message translates to:
  /// **'Carnet Plus is unlocked on this device. Mulțumim!'**
  String get plusOwned;

  /// No description provided for @plusTrialNote.
  ///
  /// In en, this message translates to:
  /// **'Your first Mod Românesc game is on the house.'**
  String get plusTrialNote;

  /// No description provided for @plusTrialUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve played your free Mod Românesc game. Carnet Plus keeps it going.'**
  String get plusTrialUsed;

  /// No description provided for @plusPending.
  ///
  /// In en, this message translates to:
  /// **'The purchase is waiting for approval. Mod Românesc unlocks once the store confirms it.'**
  String get plusPending;

  /// No description provided for @plusFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the store. Try again in a moment.'**
  String get plusFailed;

  /// No description provided for @plusNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No Carnet Plus purchase found for this store account.'**
  String get plusNothingToRestore;

  /// No description provided for @plusBadgeTrial.
  ///
  /// In en, this message translates to:
  /// **'1st game free'**
  String get plusBadgeTrial;

  /// No description provided for @plusStampOwned.
  ///
  /// In en, this message translates to:
  /// **'ACHITAT'**
  String get plusStampOwned;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ro'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ro':
      return AppLocalizationsRo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
