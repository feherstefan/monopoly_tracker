import 'dart:convert';
import 'dart:math';

import '../domain/models/game_state.dart';
import '../domain/models/ledger_entry.dart';
import '../domain/models/prompt.dart';

/// Carnet's LAN protocol, version 1.
///
/// One JSON object per WebSocket text frame, discriminated by `t`:
///
/// | from   | t          | fields                                          |
/// |--------|------------|-------------------------------------------------|
/// | client | `hello`    | proto, room, clientId, name, seat?              |
/// | host   | `welcome`  | proto, peerId, seat?, taken                     |
/// | host   | `reject`   | reason ([RejectReason] name); socket then closes|
/// | host   | `state`    | state, canUndo, struck (ledger JSON)            |
/// | host   | `roster`   | taken (seats held), you (your seat or null)     |
/// | client | `claimSeat`| playerId (null releases the seat)               |
/// | host   | `seat`     | ok, playerId (your seat after the claim)        |
/// | client | `cmd`      | id, cmd ([GameCommand] JSON)                    |
/// | host   | `result`   | id, error? ([RuleError] name), fault?           |
/// | both   | `ping`/`pong` | heartbeat                                    |
/// | host   | `closed`   | the host closed the table                       |
///
/// The host is authoritative: only it runs the engine and keeps undo. For
/// a given command the host always sends `state` before `result`, so when a
/// client's command completes its mirror already shows the outcome.
const int protocolVersion = 1;

/// Preferred host port; the host falls back to an ephemeral one.
const int defaultLanPort = 47474;

/// mDNS / Bonjour service type.
const String lanServiceType = '_carnet._tcp';

/// WebSocket path on the host.
const String lanPath = '/carnet';

abstract final class Msg {
  static const hello = 'hello';
  static const welcome = 'welcome';
  static const reject = 'reject';
  static const state = 'state';
  static const roster = 'roster';
  static const claimSeat = 'claimSeat';
  static const seat = 'seat';
  static const cmd = 'cmd';
  static const result = 'result';
  static const ping = 'ping';
  static const pong = 'pong';
  static const closed = 'closed';
}

/// Why the host turned a device away.
enum RejectReason { badRoom, protocol, kicked }

/// Why a command sent over the network did not run, other than a rule.
enum NetFault {
  /// Not connected to the host right now.
  offline,

  /// The host did not answer in time.
  timeout,

  /// The host couldn't read the command.
  malformed,

  /// The host's build doesn't know this command.
  unknownCommand,

  /// This device may not take that decision (e.g. someone else's prompt).
  forbidden,

  /// The engine refused it for a reason that isn't a rule (bad ids).
  failed,
}

String encodeMsg(Map<String, Object?> m) => jsonEncode(m);

/// Decodes one frame; null for anything that isn't a JSON object with `t`.
Map<String, dynamic>? decodeMsg(Object? frame) {
  if (frame is! String) return null;
  try {
    final v = jsonDecode(frame);
    if (v is Map<String, dynamic> && v['t'] is String) return v;
  } on FormatException {
    return null;
  }
  return null;
}

/// A fresh 4-digit room code, `0000`–`9999`.
String newRoomCode([Random? random]) =>
    (random ?? Random.secure()).nextInt(10000).toString().padLeft(4, '0');

/// Parses what a person typed: `192.168.1.20:47474`, `192.168.1.20`,
/// `ws://host:port/carnet`, `[fe80::1]:47474`. Null if it isn't an address.
Uri? parseHostAddress(String input) {
  var text = input.trim();
  if (text.isEmpty) return null;
  if (!text.contains('://')) text = 'ws://$text';
  final Uri uri;
  try {
    uri = Uri.parse(text);
  } on FormatException {
    return null;
  }
  if (uri.host.isEmpty || (uri.scheme != 'ws' && uri.scheme != 'wss')) {
    return null;
  }
  return uri.replace(
    port: uri.hasPort ? uri.port : defaultLanPort,
    path: lanPath,
  );
}

bool isRoomCode(String code) => RegExp(r'^\d{4}$').hasMatch(code.trim());

// ---- Privacy ------------------------------------------------------------

/// Ledger detail keys that reveal what a player hid from ANAF.
const _secretDetail = {'faraFactura', 'risk'};

/// A copy of [s] for the device seated as [seat] (null: a spectator).
///
/// Other players' hidden Romanian state (audit risk, evaded total,
/// successful bribes) is zeroed; their tax decisions and Fără Factură
/// savings are sealed in the ledger; their ANAF notices lose the numbers.
/// Cash, deeds and everything else at the table stay public.
GameState redactFor(GameState s, String? seat) {
  if (!s.isRomanian) return s;
  return s.copyWith(
    players: [
      for (final p in s.players)
        p.id == seat
            ? p
            : p.copyWith(
                ro: p.ro.copyWith(
                    auditRisk: 0, evadedTotal: 0, successfulBribes: 0)),
    ],
    ledger: redactLedger(s.ledger, seat),
    prompts: [
      for (final p in s.prompts)
        if (p is AuditPrompt && p.playerId != seat)
          AuditPrompt(
              id: p.id,
              playerId: p.playerId,
              evaded: 0,
              fine: 0,
              bribeCost: 0,
              bribeChance: 0)
        else
          p,
    ],
  );
}

/// Seals other players' tax decisions and Fără Factură proof.
List<LedgerEntry> redactLedger(List<LedgerEntry> ledger, String? seat) => [
      for (final e in ledger) _redactEntry(e, seat),
    ];

LedgerEntry _redactEntry(LedgerEntry e, String? seat) {
  final owner = e.fromId;
  if (owner == seat) return e;
  switch (e.type) {
    case LedgerType.taxDeclared:
    case LedgerType.taxEvaded:
    case LedgerType.faraFactura:
      return LedgerEntry(
        seq: e.seq,
        round: e.round,
        type: LedgerType.taxEvaded,
        fromId: e.fromId,
        amount: 0,
        detail: const {sealedKey: true},
      );
    case LedgerType.buildHouse:
    case LedgerType.buildHotel:
      if (!e.detail.keys.any(_secretDetail.contains)) return e;
      return LedgerEntry(
        seq: e.seq,
        round: e.round,
        type: e.type,
        fromId: e.fromId,
        toId: e.toId,
        amount: e.amount,
        propertyIds: e.propertyIds,
        detail: {
          for (final d in e.detail.entries)
            if (!_secretDetail.contains(d.key)) d.key: d.value,
        },
      );
    default:
      return e;
  }
}

/// Marks a ledger line whose details were sealed for this device.
const String sealedKey = 'sealed';

bool isSealed(LedgerEntry e) => e.detail[sealedKey] == true;

// ---- Prompt routing -----------------------------------------------------

/// Information prompts everyone at the table sees.
bool isTablePrompt(Prompt p) => p is MacroPrompt;
