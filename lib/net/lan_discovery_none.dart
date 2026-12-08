import 'lan_discovery.dart';

/// mDNS discovery isn't available on this platform.
const bool lanDiscoverySupported = false;

LanDiscovery platformDiscovery() => const NoDiscovery();
LanAdvertiser platformAdvertiser() => const NoAdvertiser();
