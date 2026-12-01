/// App-store billing via RevenueCat (company standard, see ~/.claude/IN_APP_PURCHASE.md).
///
/// RevenueCat app user id = this device's install id, so the purchase webhook credits the same
/// wallet the app reads (server: snowvill_wallet / snowvill_upgrade_village). Public SDK keys come
/// from dart-define (REVENUECAT_IOS_KEY / REVENUECAT_ANDROID_KEY); without them purchasing is off.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// `pending`: the store accepted the order but payment isn't approved yet (Play slow payment
/// method, iOS Ask to Buy). Nothing is credited until the webhook sees the completed purchase.
enum PurchaseOutcome { purchased, pending, cancelled, failed, unavailable }

/// Outcome of a failed `Purchases.purchase` by RevenueCat's numeric error code (never the name
/// string, which differs per platform). `paymentPendingError` is code 20.
PurchaseOutcome outcomeOfError(PurchasesErrorCode code) => switch (code) {
  PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
  PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
  _ => PurchaseOutcome.failed,
};

/// Purchases awaiting payment approval, kept on the device so the buy button stays blocked after a
/// restart (RevenueCat doesn't report pending purchases). Key = RevenueCat app user id (this
/// install id, which owns the wallet) + product id; value = when that purchase's payment started. Clears when the
/// wallet shows the credit, or [ttl] after the payment started (the payment was declined or expired).
class PendingPurchases {
  PendingPurchases(this._prefs, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const prefsKey = 'snowvill.purchasePending.v1';
  static const ttl = Duration(hours: 72);

  final SharedPreferences _prefs;
  final DateTime Function() _now;

  static String _id(String userId, String productId) => '$userId|$productId';

  Map<String, int> _read() {
    try {
      final raw = _prefs.getString(prefsKey);
      if (raw == null) return {};
      return Map<String, dynamic>.from(
        jsonDecode(raw) as Map,
      ).map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  void _write(Map<String, int> m) => m.isEmpty
      ? _prefs.remove(prefsKey)
      : _prefs.setString(prefsKey, jsonEncode(m));

  bool isPending(String userId, String productId) {
    final m = _read();
    final at = m[_id(userId, productId)];
    if (at == null) return false;
    if (_now().difference(DateTime.fromMillisecondsSinceEpoch(at)) < ttl) {
      return true;
    }
    m.remove(_id(userId, productId));
    _write(m);
    return false;
  }

  /// [startedAt] = when the payment sheet was opened for this purchase (the store later stamps
  /// the completed transaction with that time); the 72 hours count from it.
  void mark(String userId, String productId, DateTime startedAt) => _write(
    _read()..[_id(userId, productId)] = startedAt.millisecondsSinceEpoch,
  );

  void clear(String userId, String productId) {
    final m = _read();
    if (m.remove(_id(userId, productId)) != null) _write(m);
  }
}

class PurchaseService {
  PurchaseService(SharedPreferences prefs) : pending = PendingPurchases(prefs);

  static const _iosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');
  static const _androidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');

  Future<void>? _configuring;

  final PendingPurchases pending;
  final _changes = StreamController<void>.broadcast();

  /// Fires when RevenueCat reports new customer info (e.g. a pending payment completed) or the
  /// app returns to the foreground: screens re-read the wallet.
  Stream<void> get changes => _changes.stream;

  /// Only the pending tier's product is blocked; other tiers stay buyable.
  bool isPending(String installId, int tier) {
    final product = tierProduct[tier];
    return product != null && pending.isPending(installId, product);
  }

  void markPending(String installId, int tier, DateTime startedAt) {
    final product = tierProduct[tier];
    if (product != null) pending.mark(installId, product, startedAt);
  }

  /// The wallet shows a credit of [tier]: its pending payment (if any) went through.
  void clearPending(String installId, int tier) {
    final product = tierProduct[tier];
    if (product != null) pending.clear(installId, product);
  }

  List<int> pendingTiers(String installId) => [
    for (final e in tierProduct.entries)
      if (pending.isPending(installId, e.value)) e.key,
  ];

  bool _settling = false;

  /// App start / foreground, outside the upgrade sheet: reads the wallet ([attempts] times,
  /// [gap] apart, because the webhook credits a little after the store reports the payment) and
  /// returns the tiers whose awaited pass has arrived, clearing their pending marks. Empty when
  /// nothing is awaited (the wallet is then not read at all) or nothing has arrived yet.
  Future<List<int>> settlePending(
    String installId,
    Future<Map<int, int>> Function() wallet, {
    int attempts = 1,
    Duration gap = const Duration(seconds: 3),
  }) async {
    if (_settling) return const [];
    _settling = true;
    try {
      for (var i = 0; i < attempts; i++) {
        final waiting = pendingTiers(installId);
        if (waiting.isEmpty) return const [];
        try {
          final credits = await wallet();
          final arrived = [
            for (final t in waiting)
              if ((credits[t] ?? 0) > 0) t,
          ];
          if (arrived.isNotEmpty) {
            for (final t in arrived) {
              clearPending(installId, t);
            }
            _changes.add(null);
            return arrived;
          }
        } catch (_) {
          // Offline or server error: try again on the next attempt / foreground.
        }
        if (i + 1 < attempts) await Future<void>.delayed(gap);
      }
      return const [];
    } finally {
      _settling = false;
    }
  }

  String? get _key {
    final k = Platform.isIOS ? _iosKey : _androidKey;
    return k.isEmpty ? null : k;
  }

  bool get available => _key != null;

  Future<bool> _ensure(String installId) async {
    final key = _key;
    if (key == null) return false;
    try {
      await (_configuring ??= _configure(key, installId));
      return true;
    } on PlatformException {
      _configuring = null;
      return false;
    }
  }

  Future<void> _configure(String key, String installId) async {
    await Purchases.configure(
      PurchasesConfiguration(key)..appUserID = installId,
    );
    Purchases.addCustomerInfoUpdateListener((_) => _changes.add(null));
  }

  /// App start: configure the SDK so it posts and acknowledges/consumes purchases that completed
  /// while the app was closed (Play refunds unacknowledged purchases after 3 days), without the
  /// user having to open the upgrade sheet.
  Future<void> start(String installId) async {
    if (!await _ensure(installId)) return;
    await _syncCustomerInfo();
  }

  /// Foreground return: refresh so a payment approved in the meantime reaches the webhook and the
  /// open screen re-reads the wallet. Also configures the SDK if that failed at app start.
  Future<void> refresh(String installId) async {
    if (!await _ensure(installId)) return;
    try {
      // getCustomerInfo answers from a ~5 minute cache in the foreground.
      await Purchases.invalidateCustomerInfoCache();
    } on PlatformException {
      // Best effort.
    }
    await _syncCustomerInfo();
    _changes.add(null);
  }

  Future<void> _syncCustomerInfo() async {
    try {
      await Purchases.getCustomerInfo();
    } on PlatformException {
      // Offline: the SDK retries on the next foreground.
    }
  }

  /// The expansion package of a price tier from the current offering (package lookup key = product id).
  Future<Package?> tierPackage(String installId, int tier) async {
    final productId = tierProduct[tier];
    if (productId == null || !await _ensure(installId)) return null;
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current == null) return null;
      return current.getPackage(productId) ??
          current.availablePackages
              .where((p) => p.storeProduct.identifier.startsWith(productId))
              .firstOrNull;
    } on PlatformException {
      return null;
    }
  }

  Future<PurchaseOutcome> buy(String installId, Package package) async {
    if (!await _ensure(installId)) return PurchaseOutcome.unavailable;
    try {
      await Purchases.purchase(PurchaseParams.package(package));
      return PurchaseOutcome.purchased;
    } on PlatformException catch (e) {
      return outcomeOfError(PurchasesErrorHelper.getErrorCode(e));
    }
  }

  /// Re-syncs store purchases with RevenueCat (moves unspent credits back via the TRANSFER webhook).
  Future<bool> restore(String installId) async {
    if (!await _ensure(installId)) return false;
    try {
      await Purchases.restorePurchases();
      return true;
    } on PlatformException {
      return false;
    }
  }
}
