import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'lan_discovery.dart';
import 'lan_discovery_none.dart'
    if (dart.library.io) 'lan_discovery_bonsoir.dart' as mdns;
import 'lan_host.dart';
import 'lan_server_stub.dart' show LanServerBinding;
import 'lan_server_stub.dart' if (dart.library.io) 'lan_server_io.dart'
    as server;

export 'lan_server_stub.dart' show LanServerBinding;

typedef LanServerBinder = Future<LanServerBinding> Function({
  required int port,
  required void Function(PeerSocket peer) onPeer,
});

/// Everything platform-specific about playing on a LAN, in one place so
/// tests can swap it out.
class LanServices {
  const LanServices({
    required this.canHost,
    required this.canDiscover,
    required this.bind,
    required this.localAddresses,
    required this.deviceName,
    required this.discovery,
    required this.advertiser,
    this.connector,
  });

  /// The real thing for this platform. Web joins but never hosts or
  /// browses mDNS.
  factory LanServices.platform() => LanServices(
        canHost: server.lanHostingSupported && !kIsWeb,
        canDiscover: mdns.lanDiscoverySupported && !kIsWeb,
        bind: server.bindLanServer,
        localAddresses: server.localAddresses,
        deviceName: server.deviceName,
        discovery: mdns.platformDiscovery,
        advertiser: mdns.platformAdvertiser,
      );

  final bool canHost;
  final bool canDiscover;
  final LanServerBinder bind;
  final Future<List<String>> Function() localAddresses;
  final String Function() deviceName;
  final LanDiscovery Function() discovery;
  final LanAdvertiser Function() advertiser;

  /// Overrides how clients open sockets (tests); null uses the default.
  final WebSocketChannel Function(Uri uri)? connector;
}
