import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'lan_host.dart';
import 'lan_server_stub.dart' show LanServerBinding;
import 'protocol.dart';

export 'lan_server_stub.dart' show LanServerBinding;

/// This platform can run a table server.
const bool lanHostingSupported = true;

class _IoPeer implements PeerSocket {
  _IoPeer(this._ws, this.remoteAddress);
  final WebSocket _ws;

  @override
  final String remoteAddress;

  @override
  Stream<Object?> get frames => _ws;

  @override
  void send(String frame) => _ws.add(frame);

  @override
  Future<void> close() => _ws.close();
}

/// Binds the table server on every IPv4 interface, at [port] when free,
/// otherwise on an ephemeral port. WebSocket upgrades on [lanPath] become
/// peers; any other request gets a small JSON identity card.
Future<LanServerBinding> bindLanServer({
  required int port,
  required void Function(PeerSocket peer) onPeer,
}) async {
  HttpServer server;
  try {
    server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  } on SocketException {
    server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
  }
  server.listen((request) async {
    try {
      if (request.uri.path == lanPath &&
          WebSocketTransformer.isUpgradeRequest(request)) {
        final remote = request.connectionInfo?.remoteAddress.address ?? '';
        final ws = await WebSocketTransformer.upgrade(request);
        onPeer(_IoPeer(ws, remote));
        return;
      }
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'app': 'carnet', 'proto': protocolVersion}));
      await request.response.close();
    } catch (_) {
      // A broken handshake must not take the table down.
    }
  }, onError: (Object _) {});
  return LanServerBinding(
    port: server.port,
    close: () => server.close(force: true),
  );
}

/// This device's LAN IPv4 addresses, most likely Wi-Fi first.
Future<List<String>> localAddresses() async {
  try {
    final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4, includeLoopback: false);
    final found = <String>[];
    for (final i in interfaces) {
      for (final a in i.addresses) {
        if (!a.isLoopback && !a.isLinkLocal) found.add(a.address);
      }
    }
    int rank(String ip) => ip.startsWith('192.168.')
        ? 0
        : ip.startsWith('10.')
            ? 1
            : ip.startsWith('172.')
                ? 2
                : 3;
    found.sort((a, b) => rank(a).compareTo(rank(b)));
    return found;
  } catch (_) {
    return const [];
  }
}

/// A short label for this device in the host's list.
String deviceName() {
  try {
    final name = Platform.localHostname.split('.').first;
    return name.isEmpty ? Platform.operatingSystem : name;
  } catch (_) {
    return 'Device';
  }
}
