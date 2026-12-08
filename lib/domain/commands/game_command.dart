import '../engine/game_engine.dart';
import '../models/game_state.dart';
import '../models/trade_offer.dart';

/// Every action the bank can take, by name. The wire format uses [name], so
/// renaming a value is a protocol change.
enum CommandOp {
  endTurn,
  collectGo,
  transfer,
  payTax,
  claimPot,
  payRent,
  buyProperty,
  auctionSale,
  build,
  sellBuilding,
  mortgage,
  unmortgage,
  trade,
  sendToJail,
  leaveJail,
  gainJailCard,
  declareBankruptcy,
  dismissPrompt,
  // Romanian Mode
  resolveTax,
  buildFaraFactura,
  resolveAudit,
  takeCamatarLoan,
  createPlayerLoan,
  repayLoan,
  pickpocket,
  spin,
  resolveDosar,
}

/// A command whose JSON could not be read. Nothing was applied.
class CommandFormatException implements Exception {
  const CommandFormatException(this.message);
  final String message;

  @override
  String toString() => 'CommandFormatException: $message';
}

/// A command naming an op this build does not know, e.g. from a newer app.
class UnknownCommandException extends CommandFormatException {
  const UnknownCommandException(this.op) : super('Unknown command op "$op"');
  final String op;
}

enum _Arg { string, optString, integer, boolean, trade }

/// The argument schema of every op: name → type. Optional values may be
/// absent or null; everything else is required.
const Map<CommandOp, Map<String, _Arg>> _schema = {
  CommandOp.endTurn: {},
  CommandOp.collectGo: {'playerId': _Arg.string, 'exact': _Arg.boolean},
  CommandOp.transfer: {
    'from': _Arg.string,
    'to': _Arg.string,
    'amount': _Arg.integer,
  },
  CommandOp.payTax: {'playerId': _Arg.string, 'amount': _Arg.integer},
  CommandOp.claimPot: {'playerId': _Arg.string},
  CommandOp.payRent: {
    'playerId': _Arg.string,
    'propertyId': _Arg.string,
    'dice': _Arg.integer,
  },
  CommandOp.buyProperty: {'playerId': _Arg.string, 'propertyId': _Arg.string},
  CommandOp.auctionSale: {
    'playerId': _Arg.string,
    'propertyId': _Arg.string,
    'bid': _Arg.integer,
  },
  CommandOp.build: {'playerId': _Arg.string, 'propertyId': _Arg.string},
  CommandOp.sellBuilding: {'playerId': _Arg.string, 'propertyId': _Arg.string},
  CommandOp.mortgage: {'playerId': _Arg.string, 'propertyId': _Arg.string},
  CommandOp.unmortgage: {'playerId': _Arg.string, 'propertyId': _Arg.string},
  CommandOp.trade: {'offer': _Arg.trade},
  CommandOp.sendToJail: {'playerId': _Arg.string},
  CommandOp.leaveJail: {'playerId': _Arg.string, 'useCard': _Arg.boolean},
  CommandOp.gainJailCard: {'playerId': _Arg.string},
  CommandOp.declareBankruptcy: {
    'playerId': _Arg.string,
    'creditorId': _Arg.optString,
  },
  CommandOp.dismissPrompt: {'promptId': _Arg.integer},
  CommandOp.resolveTax: {'promptId': _Arg.integer, 'declare': _Arg.boolean},
  CommandOp.buildFaraFactura: {
    'playerId': _Arg.string,
    'propertyId': _Arg.string,
  },
  CommandOp.resolveAudit: {'promptId': _Arg.integer, 'bribe': _Arg.boolean},
  CommandOp.takeCamatarLoan: {'playerId': _Arg.string, 'amount': _Arg.integer},
  CommandOp.createPlayerLoan: {
    'lenderId': _Arg.string,
    'borrowerId': _Arg.string,
    'principal': _Arg.integer,
    'ratePercent': _Arg.integer,
  },
  CommandOp.repayLoan: {'loanId': _Arg.string, 'amount': _Arg.integer},
  CommandOp.pickpocket: {'thiefId': _Arg.string, 'victimId': _Arg.string},
  CommandOp.spin: {'playerId': _Arg.string, 'bet': _Arg.integer},
  CommandOp.resolveDosar: {'promptId': _Arg.integer, 'payStamp': _Arg.boolean},
};

/// One bank action as data: an [op] plus JSON-primitive [args].
///
/// The UI builds commands instead of closures, so the same action can run on
/// this device, be sent to a LAN host, or be replayed in a test. [apply] is
/// the only place that maps a command onto the engine.
class GameCommand {
  GameCommand._(this.op, Map<String, Object?> args)
      : args = Map.unmodifiable(args);

  final CommandOp op;

  /// JSON primitives only (a trade offer is stored as its JSON map).
  final Map<String, Object?> args;

  // ---- Vanilla ----------------------------------------------------------

  factory GameCommand.endTurn() => GameCommand._(CommandOp.endTurn, const {});

  factory GameCommand.collectGo(String playerId, {bool exact = false}) =>
      GameCommand._(
          CommandOp.collectGo, {'playerId': playerId, 'exact': exact});

  /// Player to player, or to/from the bank with [GameState.bankId].
  factory GameCommand.transfer(String from, String to, int amount) =>
      GameCommand._(
          CommandOp.transfer, {'from': from, 'to': to, 'amount': amount});

  factory GameCommand.payTax(String playerId, int baseAmount) => GameCommand._(
      CommandOp.payTax, {'playerId': playerId, 'amount': baseAmount});

  factory GameCommand.claimPot(String playerId) =>
      GameCommand._(CommandOp.claimPot, {'playerId': playerId});

  factory GameCommand.payRent(String payerId, String propertyId,
          {int dice = 0}) =>
      GameCommand._(CommandOp.payRent,
          {'playerId': payerId, 'propertyId': propertyId, 'dice': dice});

  factory GameCommand.buyProperty(String playerId, String propertyId) =>
      GameCommand._(CommandOp.buyProperty,
          {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.auctionSale(
          String winnerId, String propertyId, int bid) =>
      GameCommand._(CommandOp.auctionSale,
          {'playerId': winnerId, 'propertyId': propertyId, 'bid': bid});

  factory GameCommand.build(String playerId, String propertyId) =>
      GameCommand._(
          CommandOp.build, {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.sellBuilding(String playerId, String propertyId) =>
      GameCommand._(CommandOp.sellBuilding,
          {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.mortgage(String playerId, String propertyId) =>
      GameCommand._(
          CommandOp.mortgage, {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.unmortgage(String playerId, String propertyId) =>
      GameCommand._(CommandOp.unmortgage,
          {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.trade(TradeOffer offer) =>
      GameCommand._(CommandOp.trade, {'offer': offer.toJson()});

  factory GameCommand.sendToJail(String playerId) =>
      GameCommand._(CommandOp.sendToJail, {'playerId': playerId});

  factory GameCommand.leaveJail(String playerId, {bool useCard = false}) =>
      GameCommand._(
          CommandOp.leaveJail, {'playerId': playerId, 'useCard': useCard});

  factory GameCommand.gainJailCard(String playerId) =>
      GameCommand._(CommandOp.gainJailCard, {'playerId': playerId});

  /// To [creditorId], or to the bank when null.
  factory GameCommand.declareBankruptcy(String debtorId,
          {String? creditorId}) =>
      GameCommand._(CommandOp.declareBankruptcy,
          {'playerId': debtorId, 'creditorId': creditorId});

  /// Acknowledges an information-only prompt (clean audit, macro event).
  factory GameCommand.dismissPrompt(int promptId) =>
      GameCommand._(CommandOp.dismissPrompt, {'promptId': promptId});

  // ---- Romanian Mode ----------------------------------------------------

  factory GameCommand.resolveTax(int promptId, {required bool declare}) =>
      GameCommand._(
          CommandOp.resolveTax, {'promptId': promptId, 'declare': declare});

  factory GameCommand.buildFaraFactura(String playerId, String propertyId) =>
      GameCommand._(CommandOp.buildFaraFactura,
          {'playerId': playerId, 'propertyId': propertyId});

  factory GameCommand.resolveAudit(int promptId, {required bool bribe}) =>
      GameCommand._(
          CommandOp.resolveAudit, {'promptId': promptId, 'bribe': bribe});

  factory GameCommand.takeCamatarLoan(String playerId, int amount) =>
      GameCommand._(
          CommandOp.takeCamatarLoan, {'playerId': playerId, 'amount': amount});

  factory GameCommand.createPlayerLoan({
    required String lenderId,
    required String borrowerId,
    required int principal,
    required int ratePercent,
  }) =>
      GameCommand._(CommandOp.createPlayerLoan, {
        'lenderId': lenderId,
        'borrowerId': borrowerId,
        'principal': principal,
        'ratePercent': ratePercent,
      });

  factory GameCommand.repayLoan(String loanId, int amount) =>
      GameCommand._(CommandOp.repayLoan, {'loanId': loanId, 'amount': amount});

  factory GameCommand.pickpocket(String thiefId, String victimId) =>
      GameCommand._(
          CommandOp.pickpocket, {'thiefId': thiefId, 'victimId': victimId});

  factory GameCommand.spin(String playerId, int bet) =>
      GameCommand._(CommandOp.spin, {'playerId': playerId, 'bet': bet});

  factory GameCommand.resolveDosar(int promptId, {required bool payStamp}) =>
      GameCommand._(
          CommandOp.resolveDosar, {'promptId': promptId, 'payStamp': payStamp});

  // ---- Reading args -----------------------------------------------------

  String _s(String k) => args[k] as String;
  String? _os(String k) => args[k] as String?;
  int _i(String k) => args[k] as int;
  bool _b(String k) => args[k] as bool;

  /// The trade offer of a [CommandOp.trade] command.
  TradeOffer get offer =>
      TradeOffer.fromJson(Map<String, dynamic>.from(args['offer'] as Map));

  /// The prompt this command answers, if it answers one.
  int? get promptId => switch (op) {
        CommandOp.dismissPrompt ||
        CommandOp.resolveTax ||
        CommandOp.resolveAudit ||
        CommandOp.resolveDosar =>
          _i('promptId'),
        _ => null,
      };

  /// Runs the command. Throws `RuleException` when a rule refuses it.
  GameState apply(GameEngine e, GameState s) => switch (op) {
        CommandOp.endTurn => e.endTurn(s),
        CommandOp.collectGo =>
          e.collectGo(s, _s('playerId'), exact: _b('exact')),
        CommandOp.transfer => e.transfer(s, _s('from'), _s('to'), _i('amount')),
        CommandOp.payTax => e.payTax(s, _s('playerId'), _i('amount')),
        CommandOp.claimPot => e.claimPot(s, _s('playerId')),
        CommandOp.payRent =>
          e.payRent(s, _s('playerId'), _s('propertyId'), dice: _i('dice')),
        CommandOp.buyProperty =>
          e.buyProperty(s, _s('playerId'), _s('propertyId')),
        CommandOp.auctionSale =>
          e.auctionSale(s, _s('playerId'), _s('propertyId'), _i('bid')),
        CommandOp.build => e.build(s, _s('playerId'), _s('propertyId')),
        CommandOp.sellBuilding =>
          e.sellBuilding(s, _s('playerId'), _s('propertyId')),
        CommandOp.mortgage => e.mortgage(s, _s('playerId'), _s('propertyId')),
        CommandOp.unmortgage =>
          e.unmortgage(s, _s('playerId'), _s('propertyId')),
        CommandOp.trade => e.trade(s, offer),
        CommandOp.sendToJail => e.sendToJail(s, _s('playerId')),
        CommandOp.leaveJail =>
          e.leaveJail(s, _s('playerId'), useCard: _b('useCard')),
        CommandOp.gainJailCard => e.gainJailCard(s, _s('playerId')),
        CommandOp.declareBankruptcy =>
          e.declareBankruptcy(s, _s('playerId'), creditorId: _os('creditorId')),
        CommandOp.dismissPrompt => s.dismissPrompt(_i('promptId')),
        CommandOp.resolveTax =>
          e.romanian.resolveTax(s, _i('promptId'), declare: _b('declare')),
        CommandOp.buildFaraFactura =>
          e.romanian.buildFaraFactura(s, _s('playerId'), _s('propertyId')),
        CommandOp.resolveAudit =>
          e.romanian.resolveAudit(s, _i('promptId'), bribe: _b('bribe')),
        CommandOp.takeCamatarLoan =>
          e.romanian.takeCamatarLoan(s, _s('playerId'), _i('amount')),
        CommandOp.createPlayerLoan => e.romanian.createPlayerLoan(s,
            lenderId: _s('lenderId'),
            borrowerId: _s('borrowerId'),
            principal: _i('principal'),
            ratePercent: _i('ratePercent')),
        CommandOp.repayLoan =>
          e.romanian.repayLoan(s, _s('loanId'), _i('amount')),
        CommandOp.pickpocket =>
          e.romanian.pickpocket(s, _s('thiefId'), _s('victimId')),
        CommandOp.spin => e.romanian.spin(s, _s('playerId'), _i('bet')),
        CommandOp.resolveDosar =>
          e.romanian.resolveDosar(s, _i('promptId'), payStamp: _b('payStamp')),
      };

  // ---- JSON -------------------------------------------------------------

  Map<String, dynamic> toJson() => {'op': op.name, 'args': args};

  /// Reads a command, checking every argument against the op's schema.
  ///
  /// Throws [UnknownCommandException] for an op this build doesn't know and
  /// [CommandFormatException] for anything else malformed.
  factory GameCommand.fromJson(Object? json) {
    if (json is! Map) throw const CommandFormatException('Not an object');
    final opName = json['op'];
    if (opName is! String) {
      throw const CommandFormatException('Missing op');
    }
    CommandOp? op;
    for (final o in CommandOp.values) {
      if (o.name == opName) op = o;
    }
    if (op == null) throw UnknownCommandException(opName);
    final raw = json['args'] ?? const <String, Object?>{};
    if (raw is! Map) throw CommandFormatException('$opName: args not a map');

    final args = <String, Object?>{};
    for (final MapEntry(key: name, value: type) in _schema[op]!.entries) {
      final v = raw[name];
      final ok = switch (type) {
        _Arg.string => v is String,
        _Arg.optString => v == null || v is String,
        _Arg.integer => v is int,
        _Arg.boolean => v is bool,
        _Arg.trade => v is Map,
      };
      if (!ok) throw CommandFormatException('$opName: bad "$name"');
      if (type == _Arg.trade) {
        try {
          args[name] = TradeOffer.fromJson(
                  Map<String, dynamic>.from(v as Map<dynamic, dynamic>))
              .toJson();
        } on FormatException catch (e) {
          throw CommandFormatException('$opName: ${e.message}');
        }
      } else {
        args[name] = v;
      }
    }
    return GameCommand._(op, args);
  }

  @override
  String toString() => 'GameCommand(${op.name}, $args)';
}
