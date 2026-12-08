import 'dart:async';

import 'package:bonsoir/bonsoir.dart';

import 'lan_discovery.dart';
import 'protocol.dart';

/// mDNS discovery is available on this platform.
const bool lanDiscoverySupported = true;

LanDiscovery platformDiscovery() => _BonsoirDiscovery();
LanAdvertiser platformAdvertiser() => _BonsoirAdvertiser();

class _BonsoirDiscovery implements LanDiscovery {
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _sub;
  StreamController<List<DiscoveredHost>>? _out;
  final Map<String, DiscoveredHost> _found = {};

  @override
  Stream<List<DiscoveredHost>> start() {
    _out?.close();
    final out = StreamController<List<DiscoveredHost>>();
    _out = out;
    _found.clear();
    () async {
      try {
        final d = BonsoirDiscovery(type: lanServiceType, printLogs: false);
        _discovery = d;
        await d.initialize();
        _sub = d.eventStream?.listen((event) {
          switch (event) {
            case BonsoirDiscoveryServiceFoundEvent(:final service):
              d.serviceResolver.resolveService(service);
            case BonsoirDiscoveryServiceResolvedEvent(:final service):
            case BonsoirDiscoveryServiceUpdatedEvent(:final service):
              final host = service.hostAddresses
                      .where((a) => !a.contains(':'))
                      .firstOrNull ??
                  service.hostAddress ??
                  service.hostname;
              if (host == null || service.port <= 0) return;
              _found[service.name] = DiscoveredHost(
                  name: service.name, host: host, port: service.port);
              if (!out.isClosed) out.add(_found.values.toList());
            case BonsoirDiscoveryServiceLostEvent(:final service):
              if (_found.remove(service.name) != null && !out.isClosed) {
                out.add(_found.values.toList());
              }
            default:
              break;
          }
        }, onError: (Object e) {
          if (!out.isClosed) out.addError(e);
        });
        await d.start();
      } catch (e) {
        if (!out.isClosed) out.addError(e);
      }
    }();
    return out.stream;
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    try {
      await _discovery?.stop();
    } catch (_) {}
    _discovery = null;
    await _out?.close();
    _out = null;
  }
}

class _BonsoirAdvertiser implements LanAdvertiser {
  BonsoirBroadcast? _broadcast;

  @override
  Future<void> start({required String name, required int port}) async {
    await stop();
    try {
      final b = BonsoirBroadcast(
        printLogs: false,
        service: BonsoirService(
          name: name,
          type: lanServiceType,
          port: port,
          attributes: {'proto': '$protocolVersion'},
        ),
      );
      _broadcast = b;
      await b.initialize();
      await b.start();
    } catch (_) {
      // No mDNS here: the address and code on screen still work.
      _broadcast = null;
    }
  }

  @override
  Future<void> stop() async {
    final b = _broadcast;
    _broadcast = null;
    try {
      await b?.stop();
    } catch (_) {}
  }
}
