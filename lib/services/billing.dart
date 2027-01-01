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
  bool waiting = false;
  Timer? timeout;
  Billing(this.game, this.notify);
  bool get ready =>
      approved &&
      game.state?['billing']['ready'] == true &&
      game.state?['billing']['productId'] == 'k3_mahkota';
  void bind() {
    if (!approved || _events != null) return;
    _events = InAppPurchase.instance.purchaseStream.listen((events) {
      for (final purchase in events.where(
        (e) => e.productID == 'k3_mahkota' || packs.containsKey(e.productID),
      )) {
        _queue = _queue
            .then((_) async {
              if (!game.live) await game.connect();
              final owner = game.sync;
              if (!ready) throw const GameError('Periksa layanan pembayaran.');
              if (!canVerify(purchase.status)) {
                finish(switch (purchase.status) {
                  PurchaseStatus.pending => 'Pembayaran tertunda.',
                  PurchaseStatus.canceled => 'Pembayaran dibatalkan.',
                  _ => 'Pembayaran gagal.',
                });
                return;
              }
              // Only the server grants and then consumes or acknowledges the token.
              final result = await game.account!.request('billing/verify', {
                'productId': purchase.productID,
                'purchaseToken':
                    purchase.verificationData.serverVerificationData,
              });
              if (owner != game.sync ||
                  result['state']?['userId'] != owner?.owner) {
                return;
              }
              if (packs.containsKey(purchase.productID) &&
                  (result['granted'] != true ||
                      result['productId'] != purchase.productID)) {
                finish('Pembelian masih diperiksa.');
                return;
              }
              await game.act();
              if (owner != game.sync) return;
              final confirmed =
                  result['granted'] == true &&
                  result['productId'] == purchase.productID;
              final purchased =
                  confirmed &&
                  purchase.status == PurchaseStatus.purchased &&
                  _reported.add(
                    purchase.verificationData.serverVerificationData,
                  );
              finish(
                'Status pembelian diperbarui.',
                purchased ? purchase.productID : null,
              );
            })
            .catchError((Object _) {
              finish(
                'Verifikasi tertunda. Buka Beli Koin K lalu Pulihkan pembelian.',
              );
            });
      }
    }, onError: (Object _) => finish('Google Play belum tersedia.'));
  }

  void finish(String message, [String? sku]) {
    timeout?.cancel();
    waiting = false;
    notify(message, sku);
  }

  Future<void> query() async {
    product = null;
    offers.clear();
    final owner = game.sync;
    if (!ready) return;
    bind();
    final store = InAppPurchase.instance;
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
    waiting = true;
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
      final store = InAppPurchase.instance;
      timeout = Timer(
        const Duration(minutes: 2),
        () => finish('Periksa status di Google Play.'),
      );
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
      waiting = false;
      timeout?.cancel();
      rethrow;
    }
  }

  void close() {
    offers.clear();
    timeout?.cancel();
    _events?.cancel();
    _events = null;
    product = null;
    waiting = false;
  }
}
