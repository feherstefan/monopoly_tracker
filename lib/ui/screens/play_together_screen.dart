import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/game_state.dart';
import '../../net/lan_discovery.dart';
import '../../net/protocol.dart';
import '../../state/game_controller.dart';
import '../format/format.dart';
import '../sheets/common.dart';
import '../theme/passbook_theme.dart';
import '../widgets/paper.dart';

/// Play together on one Wi-Fi: open this device's table to others, or
/// join someone else's and pick a seat.
class PlayTogetherScreen extends ConsumerStatefulWidget {
  const PlayTogetherScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const PlayTogetherScreen()));

  @override
  ConsumerState<PlayTogetherScreen> createState() => _PlayTogetherState();
}

class _PlayTogetherState extends ConsumerState<PlayTogetherScreen> {
  final address = TextEditingController();
  final code = TextEditingController();
  bool busy = false;
  String? error;
  LanDiscovery? discovery;
  StreamSubscription<List<DiscoveredHost>>? discoverySub;
  List<DiscoveredHost> nearby = const [];
  bool discoveryFailed = false;

  @override
  void initState() {
    super.initState();
    final services = ref.read(lanServicesProvider);
    if (services.canDiscover) {
      final d = services.discovery();
      discovery = d;
      discoverySub = d.start().listen(
            (hosts) => setState(() => nearby = hosts),
            onError: (Object _) => setState(() => discoveryFailed = true),
          );
    }
  }

  @override
  void dispose() {
    discoverySub?.cancel();
    discovery?.stop();
    address.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String?> Function() task) async {
    setState(() {
      busy = true;
      error = null;
    });
    final message = await task();
    if (!mounted) return;
    setState(() {
      busy = false;
      error = message;
    });
  }

  Future<void> _host() => _run(() async {
        final l = context.l10n;
        final ok = await ref.read(gameProvider.notifier).startHosting();
        return ok ? null : l.hostFailed;
      });

  Future<void> _join() => _run(() async {
        final l = context.l10n;
        final uri = parseHostAddress(address.text);
        if (uri == null) return l.badAddress;
        if (!isRoomCode(code.text)) return l.badCode;
        final err = await ref.read(gameProvider.notifier).join(uri, code.text);
        return err == null ? null : joinErrorText(l, err);
      });

  Future<void> _seat(String? id) => _run(() async {
        final l = context.l10n;
        final ok = await ref.read(gameProvider.notifier).claimSeat(id);
        return ok ? null : l.seatTaken;
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final net = ref.watch(netProvider);
    final session = ref.watch(gameProvider);
    final services = ref.watch(lanServicesProvider);

    final children = <Widget>[
      Text(l.playTogetherIntro,
          style: archivo(15, FontWeight.w400, color: pb.inkMuted, height: 1.4)),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: _Notice(error!, icon: Icons.error_outline),
        ),
      if (busy)
        const Padding(
          padding: EdgeInsets.only(top: 14),
          child: LinearProgressIndicator(),
        ),
    ];

    switch (net.role) {
      case NetRole.client:
        children.addAll(_client(context, net, session?.state));
      case NetRole.host:
        children.addAll(_hosting(context, net, session?.state));
      case NetRole.local:
        if (services.canHost) {
          children.addAll(_hostOffer(context, session?.state));
        }
        children.addAll(_joinForm(context, services.canHost));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.playTogether)),
      body: Paper(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: children,
            ),
          ),
        ),
      ),
    );
  }

  // ---- Host ---------------------------------------------------------------

  List<Widget> _hostOffer(BuildContext context, GameState? s) {
    final l = context.l10n;
    final pb = Pb.of(context);
    return [
      FieldLabel(l.hostSection),
      if (s == null)
        Text(l.hostNeedsGame,
            style: archivo(15, FontWeight.w500, color: pb.inkMuted))
      else
        FilledButton.icon(
          onPressed: busy ? null : _host,
          icon: const Icon(Icons.wifi_tethering),
          label: Text(l.hostStart),
        ),
    ];
  }

  List<Widget> _hosting(BuildContext context, NetStatus net, GameState? s) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final seats = <String?>[null, ...?s?.players.map((p) => p.id)];
    return [
      FieldLabel(l.hostSection),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: pb.paperDeep,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: pb.rule),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.hostAddress.toUpperCase(), style: caps(pb.inkMuted)),
          const SizedBox(height: 4),
          if (net.addresses.isEmpty)
            Text(l.hostNoAddress,
                style: archivo(14, FontWeight.w500, color: pb.storno))
          else
            for (final (i, a) in net.addresses.indexed)
              SelectableText(a,
                  style: ledgerMono(i == 0 ? 22 : 15,
                      weight: FontWeight.w700,
                      color: i == 0 ? pb.ink : pb.inkMuted)),
          const SizedBox(height: 14),
          Text(l.roomCode.toUpperCase(), style: caps(pb.inkMuted)),
          Text(net.roomCode ?? '----',
              style: archivo(44, FontWeight.w800,
                  color: pb.ink, spacing: 8, height: 1.1)),
        ]),
      ),
      FieldLabel(l.thisDevicePlays),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final id in seats)
          _SeatChip(
            label: id == null ? l.wholeTable : s!.player(id).name,
            colorIndex: id == null ? null : s!.player(id).colorIndex,
            selected: net.mySeat == id,
            enabled: !busy && (id == null || !net.takenSeats.contains(id)),
            onTap: () => _seat(id),
          ),
      ]),
      FieldLabel(l.devicesHeader),
      if (net.peers.isEmpty)
        Text(l.noDevices,
            style: archivo(15, FontWeight.w500, color: pb.inkMuted)),
      for (final d in net.peers)
        Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration:
              BoxDecoration(border: Border(bottom: BorderSide(color: pb.rule))),
          child: Row(children: [
            Icon(d.online ? Icons.smartphone : Icons.phonelink_off,
                color: d.online ? pb.ink : pb.inkMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(d.name,
                        style: archivo(16, FontWeight.w700, color: pb.ink)),
                    Text(
                      [
                        d.seat == null
                            ? l.deviceWatching
                            : (s?.tryPlayer(d.seat!)?.name ?? ''),
                        if (!d.online) l.deviceOffline,
                        if (d.address.isNotEmpty) d.address,
                      ].join(' · '),
                      style: archivo(13, FontWeight.w500,
                          color: d.online ? pb.inkMuted : pb.storno),
                    ),
                  ]),
            ),
            IconButton(
              tooltip: l.kickDevice(d.name),
              onPressed: () => ref.read(gameProvider.notifier).kick(d.id),
              icon: Icon(Icons.person_remove_outlined, color: pb.storno),
            ),
          ]),
        ),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            foregroundColor: pb.storno,
            side: BorderSide(color: pb.storno, width: 1.5)),
        onPressed: busy
            ? null
            : () => _run(() async {
                  await ref.read(gameProvider.notifier).stopHosting();
                  return null;
                }),
        icon: const Icon(Icons.portable_wifi_off),
        label: Text(l.hostStop),
      ),
    ];
  }

  // ---- Join ---------------------------------------------------------------

  List<Widget> _joinForm(BuildContext context, bool canHost) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final services = ref.read(lanServicesProvider);
    return [
      FieldLabel(l.joinSection),
      if (!canHost)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(l.webJoinOnly,
              style: archivo(14, FontWeight.w500,
                  color: pb.inkMuted, height: 1.35)),
        ),
      if (services.canDiscover && !discoveryFailed) ...[
        Text(l.nearbyTables,
            style: archivo(13, FontWeight.w600, color: pb.inkMuted)),
        const SizedBox(height: 6),
        if (nearby.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.searchingTables,
                    style: archivo(14, FontWeight.w500, color: pb.inkMuted)),
              ),
            ]),
          ),
        for (final h in nearby)
          ListTile(
            contentPadding: EdgeInsets.zero,
            minTileHeight: 52,
            leading: const Icon(Icons.table_restaurant_outlined),
            title: Text(h.name,
                style: archivo(16, FontWeight.w700, color: pb.ink)),
            subtitle:
                Text(h.address, style: ledgerMono(13, color: pb.inkMuted)),
            selected: address.text == h.address,
            onTap: () => setState(() => address.text = h.address),
          ),
        const SizedBox(height: 8),
      ],
      TextField(
        controller: address,
        keyboardType: TextInputType.url,
        autocorrect: false,
        style: ledgerMono(18, weight: FontWeight.w600),
        decoration: InputDecoration(
            labelText: l.hostAddressLabel, hintText: '192.168.1.20:47474'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: code,
        keyboardType: TextInputType.number,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: archivo(26, FontWeight.w800, spacing: 6),
        decoration:
            InputDecoration(labelText: l.roomCode, hintText: l.roomCodeHint),
        onSubmitted: (_) => busy ? null : _join(),
      ),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: busy ? null : _join,
        icon: const Icon(Icons.login),
        label: Text(busy ? l.joining : l.join),
      ),
    ];
  }

  List<Widget> _client(BuildContext context, NetStatus net, GameState? s) {
    final l = context.l10n;
    final pb = Pb.of(context);
    final seats = <String?>[...?s?.players.map((p) => p.id), null];
    return [
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        const ConnectionChip(onCover: false),
        if (net.hostAddress != null) Fact(l.joinedTo(net.hostAddress!)),
      ]),
      if (net.link == LinkState.failed && net.error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: _Notice(joinErrorText(l, net.error!), icon: Icons.link_off),
        ),
      FieldLabel(l.pickSeat),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final id in seats)
          _SeatChip(
            label: id == null ? l.justWatching : s!.player(id).name,
            colorIndex: id == null ? null : s!.player(id).colorIndex,
            selected: net.mySeat == id,
            enabled: !busy &&
                net.link == LinkState.online &&
                (id == null || !net.takenSeats.contains(id)),
            onTap: () => _seat(id),
          ),
      ]),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.table_restaurant),
        label: Text(l.goToTable),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            foregroundColor: pb.storno,
            side: BorderSide(color: pb.storno, width: 1.5)),
        onPressed: busy
            ? null
            : () => _run(() async {
                  await ref.read(gameProvider.notifier).leave();
                  return null;
                }),
        icon: const Icon(Icons.logout),
        label: Text(l.leaveTable),
      ),
    ];
  }
}

/// A boxed, wrapping error line in storno red.
class _Notice extends StatelessWidget {
  const _Notice(this.text, {required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final pb = Pb.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: pb.storno, width: 1.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: pb.storno),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: archivo(14.5, FontWeight.w600,
                  color: pb.storno, height: 1.35)),
        ),
      ]),
    );
  }
}

class _SeatChip extends StatelessWidget {
  const _SeatChip({
    required this.label,
    required this.colorIndex,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int? colorIndex;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        avatar: colorIndex == null
            ? const Icon(Icons.visibility_outlined, size: 16)
            : TokenDot(colorIndex!, active: selected),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: enabled && !selected ? (_) => onTap() : null,
      );
}

/// Link status for the cover bar: "Host · 3 phones", "Connected",
/// "Reconnecting…". Tapping it opens Play together. Nothing when local.
class ConnectionChip extends ConsumerWidget {
  const ConnectionChip({super.key, this.onCover = true});
  final bool onCover;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final net = ref.watch(netProvider);
    final l = context.l10n;
    final pb = Pb.of(context);
    if (net.role == NetRole.local) return const SizedBox.shrink();
    final (String label, IconData icon, bool bad) = switch (net) {
      NetStatus(role: NetRole.host) => (
          l.netHosting(net.onlineDevices),
          Icons.wifi_tethering,
          false
        ),
      NetStatus(link: LinkState.online) => (l.netConnected, Icons.wifi, false),
      NetStatus(link: LinkState.connecting) => (
          l.netConnecting,
          Icons.wifi_find,
          false
        ),
      NetStatus(link: LinkState.reconnecting) => (
          l.netReconnecting,
          Icons.wifi_find,
          true
        ),
      _ => (l.netDisconnected, Icons.wifi_off, true),
    };
    final fg = onCover ? pb.onCover : (bad ? pb.storno : pb.ink);
    final chip = Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onCover && bad ? pb.storno : Colors.transparent,
        border: Border.all(
            color: onCover ? pb.onCover.withValues(alpha: .7) : fg, width: 1.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 6),
        Text(label, style: archivo(12.5, FontWeight.w700, color: fg)),
      ]),
    );
    if (!onCover) return chip;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => PlayTogetherScreen.open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: chip,
        ),
      ),
    );
  }
}
