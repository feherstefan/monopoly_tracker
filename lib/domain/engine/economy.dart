import '../models/board.dart';
import '../models/deed.dart';
import '../models/game_state.dart';
import '../models/macro_event.dart';

/// `percent`% of [amount], rounded half up. All Romanian Mode charges use it.
int percentOf(int amount, int percent) => (amount * percent / 100).round();

/// `percent`% of [amount], rounded down. Used for caps and limits.
int percentFloor(int amount, int percent) => (amount * percent) ~/ 100;

/// Why a rent figure is what it is; shown in the passbook as proof.
enum RentRule {
  base,
  fullSet,
  houses,
  hotel,
  railroads,
  utilityOne,
  utilityBoth,
  mortgaged,
  ownerInJail,
  dosarBlocked,
}

class RentQuote {
  const RentQuote(this.amount, this.rule, {this.count = 0, this.dice = 0});

  final int amount;
  final RentRule rule;

  /// Houses on the lot, or railroads/utilities owned.
  final int count;
  final int dice;

  Map<String, Object?> toDetail() =>
      {'rule': rule.name, 'count': count, if (dice > 0) 'dice': dice};
}

/// Pure valuation and pricing rules shared by both modes.
class Economy {
  const Economy(this.board);
  final Board board;

  bool ownsFullSet(GameState s, String ownerId, ColorGroup group) =>
      board.inGroup(group).every((p) => s.deeds[p.id]?.ownerId == ownerId);

  int _ownedInGroup(GameState s, String ownerId, ColorGroup group) => board
      .inGroup(group)
      .where((p) => s.deeds[p.id]?.ownerId == ownerId)
      .length;

  /// Rent owed for landing on [propertyId]. [dice] is required for utilities.
  RentQuote rent(GameState s, String propertyId, {int dice = 0}) {
    final def = board[propertyId];
    final deed = s.deeds[propertyId];
    if (deed == null) return const RentQuote(0, RentRule.base);
    if (deed.mortgaged) return const RentQuote(0, RentRule.mortgaged);
    final owner = s.player(deed.ownerId);
    if (s.settings.houseRules.noRentInJail && owner.inJail) {
      return const RentQuote(0, RentRule.ownerInJail);
    }
    if (s.isRomanian &&
        deed.rentBlockedThroughRound != null &&
        s.round <= deed.rentBlockedThroughRound!) {
      return const RentQuote(0, RentRule.dosarBlocked);
    }

    switch (def.kind) {
      case PropertyKind.street:
        if (deed.hasHotel) {
          return RentQuote(def.rentTable[5], RentRule.hotel, count: 5);
        }
        if (deed.houses > 0) {
          return RentQuote(def.rentTable[deed.houses], RentRule.houses,
              count: deed.houses);
        }
        final base = def.rentTable[0];
        return ownsFullSet(s, deed.ownerId, def.group)
            ? RentQuote(base * 2, RentRule.fullSet)
            : RentQuote(base, RentRule.base);
      case PropertyKind.railroad:
        final n = _ownedInGroup(s, deed.ownerId, ColorGroup.railroad);
        return RentQuote(25 * (1 << (n - 1)), RentRule.railroads, count: n);
      case PropertyKind.utility:
        final n = _ownedInGroup(s, deed.ownerId, ColorGroup.utility);
        final both = n >= 2;
        return RentQuote(dice * (both ? 10 : 4),
            both ? RentRule.utilityBoth : RentRule.utilityOne,
            count: n, dice: dice);
    }
  }

  /// What it costs to lift a mortgage: value plus 10% interest.
  int unmortgageCost(PropertyDef def) =>
      def.mortgageValue + percentOf(def.mortgageValue, 10);

  /// Book value of a deed to its owner: price and buildings at cost, minus
  /// the payoff still owed on a mortgage.
  int deedValue(Deed deed) {
    final def = board[deed.propertyId];
    final buildings = deed.houses * def.houseCost;
    final equity = deed.mortgaged ? def.price - unmortgageCost(def) : def.price;
    return equity + buildings;
  }

  /// Cash + property/house/hotel value + money lent − money borrowed.
  int netWorth(GameState s, String playerId) {
    final p = s.player(playerId);
    var total = p.cash;
    for (final d in s.deedsOf(playerId)) {
      total += deedValue(d);
    }
    for (final l in s.loans) {
      if (l.borrowerId == playerId) total -= l.principal;
      if (l.lenderId == playerId) total += l.principal;
    }
    return total;
  }

  // ---- Macro-adjusted prices ------------------------------------------

  /// Bank fines and taxes, +20% during Inflation.
  int fee(GameState s, int base) =>
      s.isRomanian && s.macroActive(MacroEventType.inflation)
          ? percentOf(base, 120)
          : base;

  /// GO payout; doubled on an exact landing when the house rule is on.
  int goPayout(GameState s, {bool exact = false}) {
    var pay = s.settings.goSalary;
    if (exact && s.settings.houseRules.doubleGoOnExact) pay *= 2;
    if (s.isRomanian && s.macroActive(MacroEventType.inflation)) {
      pay = percentOf(pay, 120);
    }
    return pay;
  }

  /// Per-round loan rate in percent; doubled during a Rate Hike.
  int loanRate(GameState s, int ratePercent) =>
      s.isRomanian && s.macroActive(MacroEventType.rateHike)
          ? ratePercent * 2
          : ratePercent;

  /// Direct purchase price; 15% off during an unspent Black Friday.
  int purchasePrice(GameState s, String propertyId) {
    final price = board[propertyId].price;
    return s.isRomanian && s.macroActive(MacroEventType.blackFriday)
        ? percentOf(price, 85)
        : price;
  }
}
