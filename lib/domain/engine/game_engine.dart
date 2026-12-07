import '../models/board.dart';
import '../models/deed.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/ledger_entry.dart';
import '../models/player.dart';
import '../models/trade_offer.dart';
import 'economy.dart';
import 'random_source.dart';
import 'romanian_rules.dart';
import 'rule_error.dart';
import 'rule_layer.dart';

/// The Vanilla bank. Every method is a pure `GameState -> GameState`
/// transition that either applies completely or throws [RuleException].
///
/// Voluntary spending (buying, building, trading) requires the cash up front.
/// Forced payments (rent, fines, interest) may push cash negative; the
/// player then mortgages, sells or declares bankruptcy.
class GameEngine {
  GameEngine(this.board, {RandomSource? random})
      : economy = Economy(board),
        random = random ?? DartRandomSource() {
    romanian = RomanianRules(this);
  }

  final Board board;
  final Economy economy;
  final RandomSource random;

  /// Romanian Mode's actions and hooks.
  late final RomanianRules romanian;

  List<RuleLayer> _layers(GameState s) => s.isRomanian ? [romanian] : const [];

  GameState _fire(GameState s, GameState Function(RuleLayer, GameState) f) {
    for (final layer in _layers(s)) {
      s = f(layer, s);
    }
    return s;
  }

  // ---- Setup ------------------------------------------------------------

  GameState newGame({
    required List<String> names,
    GameSettings settings = const GameSettings(),
  }) {
    final players = [
      for (var i = 0; i < names.length; i++)
        Player(
          id: 'p$i',
          name: names[i].trim(),
          cash: settings.startingCash,
          colorIndex: i,
        ),
    ];
    return GameState(settings: settings, players: players)
        .log(LedgerType.gameStarted, detail: {'mode': settings.mode.name});
  }

  // ---- Money helpers ----------------------------------------------------

  /// Moves money between any two parties, including the bank and the pot.
  GameState move(GameState s, String from, String to, int amount) {
    if (from == GameState.potId) s = s.copyWith(pot: s.pot - amount);
    if (to == GameState.potId) s = s.copyWith(pot: s.pot + amount);
    if (s.tryPlayer(from) != null) {
      s = s.updatePlayer(from, (p) => p.debit(amount));
    }
    if (s.tryPlayer(to) != null) {
      s = s.updatePlayer(to, (p) => p.credit(amount));
    }
    return s;
  }

  void _requireLive(GameState s, String playerId) =>
      require(!s.player(playerId).bankrupt, RuleError.playerBankrupt);

  void _requireCash(GameState s, String playerId, int amount) =>
      require(s.player(playerId).cash >= amount, RuleError.insufficientCash);

  /// Destination for fines and taxes: the Free Parking pot when that house
  /// rule is on, otherwise the bank.
  String feeSink(GameState s) =>
      s.settings.houseRules.freeParkingPot ? GameState.potId : GameState.bankId;

  // ---- Turn flow --------------------------------------------------------

  /// Passes the turn to the next live player, closing the round when the
  /// seat order wraps. Fires turn-start and round-end hooks.
  GameState endTurn(GameState s) {
    final n = s.players.length;
    if (s.livePlayers.isEmpty) return s;
    var next = s.activeIndex;
    do {
      next = (next + 1) % n;
    } while (s.players[next].bankrupt);

    final wrapped = next <= s.activeIndex;
    s = s.copyWith(activeIndex: next);
    if (wrapped) {
      final ended = s.round;
      s = s.copyWith(round: ended + 1);
      s = _fire(s, (l, st) => l.onRoundEnd(st, ended));
    }
    final id = s.players[next].id;
    return _fire(s, (l, st) => l.onTurnStart(st, id));
  }

  // ---- Bank movements ---------------------------------------------------

  GameState collectGo(GameState s, String playerId, {bool exact = false}) {
    _requireLive(s, playerId);
    final pay = economy.goPayout(s, exact: exact);
    s = move(s, GameState.bankId, playerId, pay);
    return s.log(exact ? LedgerType.goExact : LedgerType.goSalary,
        from: GameState.bankId, to: playerId, amount: pay);
  }

  /// Player to player, or player to/from bank with [GameState.bankId].
  GameState transfer(GameState s, String from, String to, int amount) {
    require(amount > 0, RuleError.invalidAmount);
    require(from != to, RuleError.samePlayer);
    final type = from == GameState.bankId
        ? LedgerType.bankPayout
        : to == GameState.bankId
            ? LedgerType.bankPayment
            : LedgerType.transfer;
    s = move(s, from, to, amount);
    return s.log(type, from: from, to: to, amount: amount);
  }

  /// A tax or fine owed to the bank (Income Tax, Luxury Tax, card fines).
  /// Inflation applies; the pot rule redirects it.
  GameState payTax(GameState s, String playerId, int baseAmount) {
    require(baseAmount > 0, RuleError.invalidAmount);
    _requireLive(s, playerId);
    final amount = economy.fee(s, baseAmount);
    final sink = feeSink(s);
    s = move(s, playerId, sink, amount);
    return s.log(LedgerType.tax,
        from: playerId, to: sink, amount: amount, detail: {'base': baseAmount});
  }

  GameState claimPot(GameState s, String playerId) {
    _requireLive(s, playerId);
    final amount = s.pot;
    require(amount > 0, RuleError.invalidAmount);
    s = move(s, GameState.potId, playerId, amount);
    return s.log(LedgerType.potClaim,
        from: GameState.potId, to: playerId, amount: amount);
  }

  // ---- Rent -------------------------------------------------------------

  GameState payRent(GameState s, String payerId, String propertyId,
      {int dice = 0}) {
    final deed = s.deeds[propertyId];
    require(deed != null, RuleError.notOwner);
    require(deed!.ownerId != payerId, RuleError.samePlayer);
    _requireLive(s, payerId);
    if (board[propertyId].kind == PropertyKind.utility) {
      require(dice >= 2 && dice <= 12, RuleError.diceRequired);
    }
    final quote = economy.rent(s, propertyId, dice: dice);
    s = move(s, payerId, deed.ownerId, quote.amount);
    s = s.log(LedgerType.rent,
        from: payerId,
        to: deed.ownerId,
        amount: quote.amount,
        propertyIds: [propertyId],
        detail: quote.toDetail());
    if (quote.amount == 0) return s;
    return _fire(
        s,
        (l, st) =>
            l.onRentCollected(st, deed.ownerId, quote.amount, propertyId));
  }

  // ---- Ownership --------------------------------------------------------

  GameState buyProperty(GameState s, String playerId, String propertyId) {
    require(!s.deeds.containsKey(propertyId), RuleError.alreadyOwned);
    _requireLive(s, playerId);
    final price = economy.purchasePrice(s, propertyId);
    _requireCash(s, playerId, price);
    final discounted = price != board[propertyId].price;
    if (discounted) s = s.copyWith(macro: s.macro!.consume());
    s = move(s, playerId, GameState.bankId, price);
    s = s.putDeed(Deed(propertyId: propertyId, ownerId: playerId));
    s = s.log(LedgerType.purchase,
        from: playerId,
        to: GameState.bankId,
        amount: price,
        propertyIds: [propertyId],
        detail: {if (discounted) 'list': board[propertyId].price});
    return _fire(s, (l, st) => l.onPropertyAcquired(st, playerId, propertyId));
  }

  /// Settles a Quick Auction.
  GameState auctionSale(
      GameState s, String winnerId, String propertyId, int bid) {
    require(!s.deeds.containsKey(propertyId), RuleError.alreadyOwned);
    require(bid > 0, RuleError.invalidAmount);
    _requireLive(s, winnerId);
    _requireCash(s, winnerId, bid);
    s = move(s, winnerId, GameState.bankId, bid);
    s = s.putDeed(Deed(propertyId: propertyId, ownerId: winnerId));
    s = s.log(LedgerType.auction,
        from: winnerId,
        to: GameState.bankId,
        amount: bid,
        propertyIds: [propertyId]);
    return _fire(s, (l, st) => l.onPropertyAcquired(st, winnerId, propertyId));
  }

  /// Checks the official building rules for one more building on a lot:
  /// full set, nothing mortgaged in it, and even building across the set.
  void checkCanBuild(GameState s, String playerId, String propertyId) {
    final def = board[propertyId];
    final deed = s.deeds[propertyId];
    require(deed != null && deed.ownerId == playerId, RuleError.notOwner);
    require(def.isStreet, RuleError.notStreet);
    require(
        economy.ownsFullSet(s, playerId, def.group), RuleError.incompleteSet);
    final group = board.inGroup(def.group).map((p) => s.deeds[p.id]!).toList();
    require(group.every((d) => !d.mortgaged), RuleError.groupMortgaged);
    require(deed!.houses < Deed.hotel, RuleError.maxBuildings);
    final minHouses =
        group.map((d) => d.houses).reduce((a, b) => a < b ? a : b);
    require(deed.houses == minHouses, RuleError.unevenBuilding);
  }

  /// Builds one house (or the hotel on a 4-house lot) at [cost]; Romanian
  /// Mode's Fără Factură calls this with a discounted cost.
  GameState build(GameState s, String playerId, String propertyId,
      {int? cost, Map<String, Object?> detail = const {}}) {
    _requireLive(s, playerId);
    checkCanBuild(s, playerId, propertyId);
    final price = cost ?? board[propertyId].houseCost;
    _requireCash(s, playerId, price);
    final deed = s.deeds[propertyId]!;
    final houses = deed.houses + 1;
    s = move(s, playerId, GameState.bankId, price);
    s = s.putDeed(deed.copyWith(houses: houses));
    final hotel = houses == Deed.hotel;
    s = s.log(hotel ? LedgerType.buildHotel : LedgerType.buildHouse,
        from: playerId,
        to: GameState.bankId,
        amount: price,
        propertyIds: [propertyId],
        detail: {'houses': houses, ...detail});
    return hotel
        ? _fire(s, (l, st) => l.onHotelBuilt(st, playerId, propertyId))
        : s;
  }

  /// Sells one building back to the bank at half the house cost, evenly.
  GameState sellBuilding(GameState s, String playerId, String propertyId) {
    final def = board[propertyId];
    final deed = s.deeds[propertyId];
    require(deed != null && deed.ownerId == playerId, RuleError.notOwner);
    require(deed!.houses > 0, RuleError.noBuildings);
    final maxHouses = board
        .inGroup(def.group)
        .map((p) => s.deeds[p.id]?.houses ?? 0)
        .reduce((a, b) => a > b ? a : b);
    require(deed.houses == maxHouses, RuleError.unevenBuilding);
    final refund = def.houseCost ~/ 2;
    s = move(s, GameState.bankId, playerId, refund);
    s = s.putDeed(deed.copyWith(houses: deed.houses - 1));
    return s.log(LedgerType.sellBuilding,
        from: GameState.bankId,
        to: playerId,
        amount: refund,
        propertyIds: [propertyId],
        detail: {'houses': deed.houses - 1});
  }

  GameState mortgage(GameState s, String playerId, String propertyId) {
    final def = board[propertyId];
    final deed = s.deeds[propertyId];
    require(deed != null && deed.ownerId == playerId, RuleError.notOwner);
    require(!deed!.mortgaged, RuleError.alreadyMortgaged);
    final groupBuilt = def.isStreet &&
        board.inGroup(def.group).any((p) => (s.deeds[p.id]?.houses ?? 0) > 0);
    require(!groupBuilt, RuleError.groupHasBuildings);
    s = move(s, GameState.bankId, playerId, def.mortgageValue);
    s = s.putDeed(deed.copyWith(mortgaged: true));
    return s.log(LedgerType.mortgage,
        from: GameState.bankId,
        to: playerId,
        amount: def.mortgageValue,
        propertyIds: [propertyId]);
  }

  /// Lifts a mortgage for its value plus 10% interest.
  GameState unmortgage(GameState s, String playerId, String propertyId) {
    final def = board[propertyId];
    final deed = s.deeds[propertyId];
    require(deed != null && deed.ownerId == playerId, RuleError.notOwner);
    require(deed!.mortgaged, RuleError.notMortgaged);
    final cost = economy.unmortgageCost(def);
    _requireCash(s, playerId, cost);
    s = move(s, playerId, GameState.bankId, cost);
    s = s.putDeed(deed.copyWith(mortgaged: false));
    return s.log(LedgerType.unmortgage,
        from: playerId,
        to: GameState.bankId,
        amount: cost,
        propertyIds: [
          propertyId
        ],
        detail: {
          'value': def.mortgageValue,
          'interest': cost - def.mortgageValue
        });
  }

  // ---- Trades -----------------------------------------------------------

  /// Swaps cash, deeds and jail cards in one atomic step. Deeds must carry
  /// no buildings in their colour group; mortgaged deeds move as they are.
  GameState trade(GameState s, TradeOffer offer) {
    final a = offer.a, b = offer.b;
    require(a.playerId != b.playerId, RuleError.samePlayer);
    require(!offer.isEmpty, RuleError.tradeInvalid);
    for (final side in [a, b]) {
      _requireLive(s, side.playerId);
      final p = s.player(side.playerId);
      require(side.cash >= 0 && side.jailCards >= 0, RuleError.invalidAmount);
      require(p.cash >= side.cash, RuleError.insufficientCash);
      require(p.jailCards >= side.jailCards, RuleError.noJailCard);
      for (final id in side.propertyIds) {
        require(s.deeds[id]?.ownerId == side.playerId, RuleError.notOwner);
        final def = board[id];
        final built = def.isStreet &&
            board
                .inGroup(def.group)
                .any((q) => (s.deeds[q.id]?.houses ?? 0) > 0);
        require(!built, RuleError.groupHasBuildings);
      }
    }

    s = move(s, a.playerId, b.playerId, a.cash);
    s = move(s, b.playerId, a.playerId, b.cash);
    for (final id in a.propertyIds) {
      s = s.putDeed(s.deeds[id]!.copyWith(ownerId: b.playerId));
    }
    for (final id in b.propertyIds) {
      s = s.putDeed(s.deeds[id]!.copyWith(ownerId: a.playerId));
    }
    s = s.updatePlayer(a.playerId,
        (p) => p.copyWith(jailCards: p.jailCards - a.jailCards + b.jailCards));
    s = s.updatePlayer(b.playerId,
        (p) => p.copyWith(jailCards: p.jailCards - b.jailCards + a.jailCards));
    return s
        .log(LedgerType.trade, from: a.playerId, to: b.playerId, propertyIds: [
      ...a.propertyIds,
      ...b.propertyIds
    ], detail: {
      'aCash': a.cash,
      'bCash': b.cash,
      'aProps': a.propertyIds.length,
      'bProps': b.propertyIds.length,
      'aCards': a.jailCards,
      'bCards': b.jailCards,
    });
  }

  // ---- Jail -------------------------------------------------------------

  GameState sendToJail(GameState s, String playerId) {
    s = s.updatePlayer(playerId, (p) => p.copyWith(inJail: true));
    return s.log(LedgerType.jailIn, to: playerId);
  }

  /// Leaves jail by paying the 50 fine, or by spending a card.
  GameState leaveJail(GameState s, String playerId, {bool useCard = false}) {
    final p = s.player(playerId);
    require(p.inJail, RuleError.notInJail);
    if (useCard) {
      require(p.jailCards > 0, RuleError.noJailCard);
      s = s.updatePlayer(playerId,
          (p) => p.copyWith(inJail: false, jailCards: p.jailCards - 1));
      return s.log(LedgerType.jailCardUsed, from: playerId);
    }
    final fine = economy.fee(s, 50);
    final sink = feeSink(s);
    s = move(s, playerId, sink, fine);
    s = s.updatePlayer(playerId, (p) => p.copyWith(inJail: false));
    return s.log(LedgerType.jailOut, from: playerId, to: sink, amount: fine);
  }

  GameState gainJailCard(GameState s, String playerId) {
    s = s.updatePlayer(playerId, (p) => p.copyWith(jailCards: p.jailCards + 1));
    return s.log(LedgerType.jailCardGained, to: playerId);
  }

  // ---- Bankruptcy -------------------------------------------------------

  /// Liquidates [debtorId]. Buildings go back to the bank at half cost, then
  /// everything left goes to [creditorId], or back to the bank when null.
  GameState declareBankruptcy(GameState s, String debtorId,
      {String? creditorId}) {
    require(debtorId != creditorId, RuleError.samePlayer);
    _requireLive(s, debtorId);

    // 1. Sell every building at half price.
    var buildingCash = 0;
    for (final d in s.deedsOf(debtorId).toList()) {
      if (d.houses > 0) {
        buildingCash += d.houses * (board[d.propertyId].houseCost ~/ 2);
        s = s.putDeed(d.copyWith(houses: 0));
      }
    }
    s = s.updatePlayer(debtorId, (p) => p.credit(buildingCash));

    final debtor = s.player(debtorId);
    final deedIds = s.deedsOf(debtorId).map((d) => d.propertyId).toList();
    final handed = debtor.cash > 0 ? debtor.cash : 0;

    if (creditorId != null) {
      s = s.updatePlayer(
          creditorId,
          (p) => p.copyWith(
              cash: p.cash + handed,
              jailCards: p.jailCards + debtor.jailCards));
      for (final id in deedIds) {
        s = s.putDeed(s.deeds[id]!.copyWith(ownerId: creditorId));
      }
    } else {
      for (final id in deedIds) {
        s = s.removeDeed(id);
      }
    }

    // Debts owed by the debtor die with them; debts owed to them pass on.
    s = s.copyWith(loans: [
      for (final l in s.loans)
        if (l.borrowerId != debtorId)
          if (l.lenderId != debtorId)
            l
          else if (creditorId != null && creditorId != l.borrowerId)
            l.copyWith(lenderId: creditorId),
    ]);

    s = s.updatePlayer(
        debtorId,
        (p) =>
            p.copyWith(cash: 0, jailCards: 0, inJail: false, bankrupt: true));
    return s.log(LedgerType.bankruptcy,
        from: debtorId,
        to: creditorId ?? GameState.bankId,
        amount: handed,
        propertyIds: deedIds,
        detail: {'buildings': buildingCash});
  }
}
