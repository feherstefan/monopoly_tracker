/// A table found on the local network.
class DiscoveredHost {
  const DiscoveredHost(
      {required this.name, required this.host, required this.port});

  final String name;
  final String host;
  final int port;

  String get address => host.contains(':') ? '[$host]:$port' : '$host:$port';

  @override
  bool operator ==(Object other) =>
      other is DiscoveredHost &&
      other.name == name &&
      other.host == host &&
      other.port == port;

  @override
  int get hashCode => Object.hash(name, host, port);
}

/// Finds tables advertised over mDNS / Bonjour.
abstract class LanDiscovery {
  /// Emits the full list each time it changes. Errors mean discovery is
  /// unavailable here; manual join still works.
  Stream<List<DiscoveredHost>> start();
  Future<void> stop();
}

/// Advertises this device's table over mDNS / Bonjour.
abstract class LanAdvertiser {
  Future<void> start({required String name, required int port});
  Future<void> stop();
}

/// Discovery for platforms without mDNS (web, tests).
class NoDiscovery implements LanDiscovery {
  const NoDiscovery();
  @override
  Stream<List<DiscoveredHost>> start() => const Stream.empty();
  @override
  Future<void> stop() async {}
}

class NoAdvertiser implements LanAdvertiser {
  const NoAdvertiser();
  @override
  Future<void> start({required String name, required int port}) async {}
  @override
  Future<void> stop() async {}
}
