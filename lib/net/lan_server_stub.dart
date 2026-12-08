import 'lan_host.dart';

/// Browsers can't accept connections, so they can't host a table.
const bool lanHostingSupported = false;

/// A running table server.
class LanServerBinding {
  const LanServerBinding({required this.port, required this.close});

  /// The port actually bound (the preferred one, or an ephemeral fallback).
  final int port;
  final Future<void> Function() close;
}

Future<LanServerBinding> bindLanServer({
  required int port,
  required void Function(PeerSocket peer) onPeer,
}) =>
    throw UnsupportedError('This platform cannot host a table');

Future<List<String>> localAddresses() async => const [];

String deviceName() => 'Browser';
