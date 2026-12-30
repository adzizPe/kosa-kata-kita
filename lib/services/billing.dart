import 'dart:async';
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
    currency == 'IDR' &&
    micros == 29000000000 &&
    recurring;
bool canVerify(PurchaseStatus status) =>
    status == PurchaseStatus.restored || status == PurchaseStatus.purchased;

class Billing {
  static const approved = bool.fromEnvironment('K3_PLAY_APPROVED');
  final Game game;
  final void Function(String) notify;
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
    if (!ready || _events != null) return;
    _events = InAppPurchase.instance.purchaseStream.listen((events) {
      final owner = game.sync;
      for (final purchase in events.where((e) => e.productID == 'k3_mahkota')) {
        _queue = _queue
            .then((_) async {
              if (owner != game.sync || !ready) return;
              if (!canVerify(purchase.status)) {
                finish(switch (purchase.status) {
                  PurchaseStatus.pending => 'Pembayaran tertunda.',
                  PurchaseStatus.canceled => 'Pembayaran dibatalkan.',
                  _ => 'Pembayaran gagal.',
                });
                return;
              }
              // The audited server uses subscriptionsv2 and acknowledges verified purchases.
              final result = await game.account!.request('billing/verify', {
                'purchaseToken':
                    purchase.verificationData.serverVerificationData,
              });
              if (owner != game.sync ||
                  result['state']?['userId'] != owner?.owner) {
                return;
              }
              await game.act();
              if (owner == game.sync) finish('Status Mahkota diperbarui.');
            })
            .catchError((Object _) {
              finish('Verifikasi tertunda. Pulihkan transaksi dari profil.');
            });
      }
    }, onError: (Object _) => finish('Google Play belum tersedia.'));
  }

  void finish(String message) {
    timeout?.cancel();
    waiting = false;
    notify(message);
  }

  Future<void> query() async {
    product = null;
    if (!ready) return;
    bind();
    final store = InAppPurchase.instance;
    if (!await store.isAvailable()) return;
    final result = await store.queryProductDetails({'k3_mahkota'});
    if (result.error != null) return;
    for (final p
        in result.productDetails.whereType<GooglePlayProductDetails>()) {
      final i = p.subscriptionIndex;
      if (i == null) continue;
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
        return;
      }
    }
  }

  Future<void> start({bool restore = false}) async {
    if (!ready || waiting) {
      throw const GameError('Pembelian Google Play belum tersedia.');
    }
    final session = game.sync;
    waiting = true;
    try {
      bind();
      final intent = await game.account!.request('billing/intent', {});
      if (intent['productId'] != 'k3_mahkota' ||
          session != game.sync ||
          intent['accountId'] is! String) {
        throw const GameError('Paket belum tersedia.');
      }
      final id = intent['accountId'] as String;
      final store = InAppPurchase.instance;
      timeout = Timer(
        const Duration(minutes: 2),
        () => finish('Periksa status melalui profil.'),
      );
      if (restore) {
        await store.restorePurchases(applicationUserName: id);
        finish('Pemeriksaan pembelian diminta.');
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
    timeout?.cancel();
    _events?.cancel();
    _events = null;
    product = null;
    waiting = false;
  }
}
