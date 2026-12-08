import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/billing.dart';
import 'game_controller.dart';

/// The store connection for this platform; tests override it.
final billingProvider = Provider<Billing>((ref) {
  final b = Billing.platform();
  ref.onDispose(b.dispose);
  return b;
});

enum PlusBusy { none, buying, restoring }

enum PlusNotice { none, pending, failed, nothingToRestore }

/// Carnet Plus on this device.
///
/// Plus unlocks Romanian Mode. Every device gets one Romanian game free.
/// Only the device that starts a game needs Plus: joined devices play
/// whatever mode the host runs.
class PlusState {
  const PlusState({
    required this.owned,
    required this.trialUsed,
    required this.hasStore,
    this.price,
    this.busy = PlusBusy.none,
    this.notice = PlusNotice.none,
  });

  final bool owned;
  final bool trialUsed;
  final bool hasStore;
  final String? price;
  final PlusBusy busy;
  final PlusNotice notice;

  /// Plus is owned, or there is no store to sell it through.
  bool get unlocked => owned || !hasStore;

  /// Romanian Mode can be started right now (owned, or the free game).
  bool get canStartRomanian => unlocked || !trialUsed;

  /// The next Romanian game is the free one.
  bool get onTrial => !unlocked && !trialUsed;

  PlusState copyWith({
    bool? owned,
    bool? trialUsed,
    String? price,
    PlusBusy? busy,
    PlusNotice? notice,
  }) =>
      PlusState(
        owned: owned ?? this.owned,
        trialUsed: trialUsed ?? this.trialUsed,
        hasStore: hasStore,
        price: price ?? this.price,
        busy: busy ?? this.busy,
        notice: notice ?? this.notice,
      );
}

final plusProvider =
    NotifierProvider<PlusController, PlusState>(PlusController.new);

class PlusController extends Notifier<PlusState> {
  Timer? _restoreTimeout;

  /// A quiet restore at launch: only a found purchase is reported.
  bool _quiet = false;

  @override
  PlusState build() {
    final storage = ref.read(storageProvider);
    final billing = ref.watch(billingProvider);
    final sub = billing.events.listen(_onEvent);
    ref.onDispose(() {
      sub.cancel();
      _restoreTimeout?.cancel();
    });
    final owned = storage.loadPlusOwned();
    if (billing.hasStore) {
      billing.price().then((p) {
        if (p != null) state = state.copyWith(price: p);
      }, onError: (_) {});
      // Google Play replays past purchases without any UI, so a reinstall
      // finds Plus by itself. (StoreKit may ask for a sign-in: iOS waits
      // for the Restore button.)
      if (!owned && billing.restoresSilently) {
        _quiet = true;
        billing.restore().catchError((_) => _quiet = false);
      }
    }
    return PlusState(
      owned: owned,
      trialUsed: storage.loadPlusTrialUsed(),
      hasStore: billing.hasStore,
    );
  }

  void _onEvent(BillingEvent e) {
    if (_quiet && state.busy == PlusBusy.none && e != BillingEvent.owned) {
      return;
    }
    _quiet = false;
    _restoreTimeout?.cancel();
    switch (e) {
      case BillingEvent.owned:
        ref.read(storageProvider).savePlusOwned(true);
        state = state.copyWith(
            owned: true, busy: PlusBusy.none, notice: PlusNotice.none);
      case BillingEvent.pending:
        state =
            state.copyWith(busy: PlusBusy.none, notice: PlusNotice.pending);
      case BillingEvent.canceled:
        state = state.copyWith(busy: PlusBusy.none, notice: PlusNotice.none);
      case BillingEvent.failed:
        state = state.copyWith(busy: PlusBusy.none, notice: PlusNotice.failed);
    }
  }

  Future<void> buy() async {
    if (state.owned || state.busy != PlusBusy.none) return;
    state = state.copyWith(busy: PlusBusy.buying, notice: PlusNotice.none);
    try {
      await ref.read(billingProvider).buy();
    } catch (_) {
      _onEvent(BillingEvent.failed);
    }
  }

  /// Stores replay owned purchases and say nothing when there are none, so
  /// silence after a while means there was nothing to restore.
  Future<void> restore({Duration wait = const Duration(seconds: 8)}) async {
    if (state.owned || state.busy != PlusBusy.none) return;
    state = state.copyWith(busy: PlusBusy.restoring, notice: PlusNotice.none);
    try {
      await ref.read(billingProvider).restore();
    } catch (_) {
      _onEvent(BillingEvent.failed);
      return;
    }
    if (state.busy != PlusBusy.restoring) return;
    _restoreTimeout = Timer(wait, () {
      if (state.busy == PlusBusy.restoring) {
        state = state.copyWith(
            busy: PlusBusy.none, notice: PlusNotice.nothingToRestore);
      }
    });
  }

  /// Spends the free Romanian game. Called when one starts without Plus.
  void useTrial() {
    if (state.unlocked || state.trialUsed) return;
    ref.read(storageProvider).savePlusTrialUsed();
    state = state.copyWith(trialUsed: true);
  }

  void dismissNotice() => state = state.copyWith(notice: PlusNotice.none);
}
