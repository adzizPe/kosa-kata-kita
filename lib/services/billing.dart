import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import '../game/engine.dart';
import '../data/game.dart';

bool eligiblePlan(
  String product,
  String plan,
  String? offer,
  String period,
  String currency,
  int micros,
  bool recurring,
) =>
    product == 'k3_mahkota' &&
    plan == 'mingguan' &&
    offer == null &&
    period == 'P1W' &&
    currency.isNotEmpty &&
    micros >= 10000 &&
    recurring;
bool canVerify(PurchaseStatus status) =>
    status == PurchaseStatus.restored || status == PurchaseStatus.purchased;

class Billing {
  static const packs = {
    'k3_koin_25': ('25 Koin K', 5000),
    'k3_koin_60': ('60 Koin K', 10000),
    'k3_bebas_48j': ('Bebas iklan otomatis 48 jam', 4000),
  };
  final offers = <String, GooglePlayProductDetails>{};
  bool offered(String id) =>
      ready &&
      packs.containsKey(id) &&
      (game.state?['billing']?['oneTimeProducts'] as List?)?.contains(id) ==
          true;
  static const approved = bool.fromEnvironment('K3_PLAY_APPROVED');
  final Game game;
  final void Function(String, String?) notify;
  final _reported = <String>{};
  StreamSubscription<List<PurchaseDetails>>? _events;
  Future<void> _queue = Future.value();
  GooglePlayProductDetails? product;
  Timer? timeout, _resumeTimer;
  final InAppPurchase? _testStore;
  InAppPurchase get _store => _testStore ?? InAppPurchase.instance;
  final Future<List<PurchaseDetails>> Function()? _lookup;
  String? _checkout;
  bool _inPlay = false, _leftApp = false, _closed = false;
  int _attempt = 0;
  bool get waiting => _checkout != null;

  Billing(this.game, this.notify) : _testStore = null, _lookup = null;
  @visibleForTesting
  Billing.simulated(
    this.game,
    this.notify,
    InAppPurchase store,
    Future<List<PurchaseDetails>> Function() lookup,
  ) : _testStore = store,
      _lookup = lookup;
  bool get _enabled => !_closed && (approved || _testStore != null);
  bool get ready =>
      _enabled &&
      game.state?['billing']?['ready'] == true &&
      game.state?['billing']?['productId'] == 'k3_mahkota';
  void bind() {
    if (!_enabled || _events != null) return;
    _events = _store.purchaseStream.listen(
      _receive,
      onError: (Object _) {
        if (_inPlay) finish('Google Play belum tersedia.');
      },
    );
  }

  void _receive(List<PurchaseDetails> events) {
    if (_closed) return;
    for (final purchase in events) {
      final sku = purchase.productID;
      // Play can return USER_CANCELED with no purchases and an empty SKU.
      // Resolve the visible sheet before any server work or SKU filtering.
      if (!canVerify(purchase.status)) {
        if (_inPlay && (sku.isEmpty || sku == _checkout)) {
          finish(switch (purchase.status) {
            PurchaseStatus.pending => 'Pembayaran tertunda.',
            PurchaseStatus.canceled => '',
            _ => 'Pembayaran gagal.',
          });
        }
        continue;
      }
      if (sku != 'k3_mahkota' && !packs.containsKey(sku)) continue;
      final active = _inPlay && sku == _checkout;
      final attempt = _attempt;
      if (active) {
        _inPlay = false;
        _resumeTimer?.cancel();
      }
      void report(String message, [String? productId]) {
        if (_closed || (waiting && (!active || attempt != _attempt))) return;
        finish(message, productId);
      }

      _queue = _queue
          .then((_) async {
            if (!game.live) await game.connect();
            final owner = game.sync;
            if (!ready) throw const GameError('Periksa layanan pembayaran.');
            final token = purchase.verificationData.serverVerificationData;
            // Keep the server as the only authority for grants, including late events.
            final result = await game.account!.request('billing/verify', {
              'productId': sku,
              'purchaseToken': token,
            });
            if (owner != game.sync ||
                result['state']?['userId'] != owner?.owner) {
              report('Periksa akun pembelian Google Play.');
              return;
            }
            final confirmed =
                result['granted'] == true && result['productId'] == sku;
            if (packs.containsKey(sku) && !confirmed) {
              report('Pembelian masih diperiksa.');
              return;
            }
            await game.act();
            if (owner != game.sync) return;
            final purchased =
                confirmed &&
                purchase.status == PurchaseStatus.purchased &&
                _reported.add(token);
            report('Status pembelian diperbarui.', purchased ? sku : null);
          })
          .catchError((Object _) {
            report(
              'Verifikasi tertunda. Buka Beli Koin K lalu Pulihkan pembelian.',
            );
          });
    }
  }

  // Returning to K3 does not prove cancellation. Recover an omitted callback
  // from Play first, without opening checkout or submitting another payment.
  bool lifecycle(bool resumed) {
    if (!resumed) {
      if (_inPlay) _leftApp = true;
      _resumeTimer?.cancel();
      return false;
    }
    if (!_leftApp) return false;
    _leftApp = false;
    if (_inPlay) {
      final attempt = _attempt;
      _resumeTimer = Timer(
        const Duration(milliseconds: 700),
        () => _recover(attempt),
      );
    }
    return true;
  }

  Future<List<PurchaseDetails>> _owned() async {
    if (_lookup != null) return _lookup();
    final result = await _store
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (result.error != null) {
      throw const GameError('Google Play belum tersedia.');
    }
    return result.pastPurchases;
  }

  Future<void> _recover(int attempt) async {
    bool current() => !_closed && _inPlay && attempt == _attempt && !_leftApp;
    if (!current()) return;
    try {
      final purchases = await _owned().timeout(const Duration(seconds: 5));
      if (!current()) return;
      final matches = purchases.where((p) => p.productID == _checkout).toList();
      if (matches.isEmpty) {
        finish('');
      } else {
        _receive(matches);
      }
    } catch (_) {
      if (current()) {
        finish('Periksa pesanan di Google Play sebelum membeli lagi.');
      }
    }
  }

  void _clear() {
    _resumeTimer?.cancel();
    timeout?.cancel();
    _checkout = null;
    _inPlay = false;
  }

  void finish(String message, [String? sku]) {
    _clear();
    if (!_closed) notify(message, sku);
  }

  Future<void> query() async {
    final owner = game.sync;
    if (!ready) return;
    bind();
    final store = _store;
    if (!await store.isAvailable()) return;
    final result = await store.queryProductDetails({
      'k3_mahkota',
      ...packs.keys.where(offered),
    });
    if (owner != game.sync || !ready) return;
    if (result.error != null) debugPrint('K3 Play ${result.error!.code}');
    if (result.notFoundIDs.isNotEmpty) {
      debugPrint('K3 Play produk tidak ditemukan ${result.notFoundIDs}');
    }
    if (result.error != null || waiting) return;
    product = null;
    offers.clear();
    for (final p
        in result.productDetails.whereType<GooglePlayProductDetails>()) {
      final i = p.subscriptionIndex;
      if (i == null) {
        final one = p.productDetails.oneTimePurchaseOfferDetails;
        if (offered(p.id) &&
            one != null &&
            one.priceCurrencyCode.isNotEmpty &&
            one.priceAmountMicros > 0) {
          offers[p.id] = p;
        }
        continue;
      }
      final offer = p.productDetails.subscriptionOfferDetails![i];
      if (offer.pricingPhases.length != 1) continue;
      final phase = offer.pricingPhases.single;
      if (eligiblePlan(
        p.id,
        offer.basePlanId,
        offer.offerId,
        phase.billingPeriod,
        phase.priceCurrencyCode,
        phase.priceAmountMicros,
        phase.recurrenceMode == RecurrenceMode.infiniteRecurring,
      )) {
        product = p;
      }
    }
  }

  Future<void> start({bool restore = false, String sku = 'k3_mahkota'}) async {
    if (!ready || waiting) {
      throw const GameError('Pembelian Google Play belum tersedia.');
    }
    final session = game.sync;
    _attempt++;
    _checkout = restore ? 'restore' : sku;
    _leftApp = false;
    try {
      bind();
      final intent = await game.account!.request('billing/intent', {
        'productId': sku,
      });
      if (intent['productId'] != sku ||
          session != game.sync ||
          intent['accountId'] is! String) {
        throw const GameError('Paket belum tersedia.');
      }
      final id = intent['accountId'] as String;
      final store = _store;
      timeout = Timer(
        const Duration(minutes: 2),
        () => finish('Periksa status di Google Play.'),
      );
      _inPlay = !restore;
      if (restore) {
        await store.restorePurchases(applicationUserName: id);
        finish('Pemeriksaan pembelian diminta.');
      } else if (packs.containsKey(sku)) {
        final pack = offers[sku];
        if (!offered(sku) ||
            pack == null ||
            !await store.buyConsumable(
              purchaseParam: GooglePlayPurchaseParam(
                productDetails: pack,
                applicationUserName: id,
              ),
              autoConsume: false,
            )) {
          throw const GameError('Paket belum tersedia.');
        }
      } else {
        final p = product;
        if (p == null ||
            !await store.buyNonConsumable(
              purchaseParam: GooglePlayPurchaseParam(
                productDetails: p,
                applicationUserName: id,
                offerToken: p.offerToken,
              ),
            )) {
          throw const GameError('Pembayaran belum dapat dibuka.');
        }
      }
    } catch (_) {
      _clear();
      rethrow;
    }
  }

  void close() {
    offers.clear();
    _closed = true;
    _clear();
    _events?.cancel();
    _events = null;
    product = null;
  }
}
