import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:kosa_kata_kita/app.dart';
import 'package:kosa_kata_kita/data/account.dart';
import 'package:kosa_kata_kita/data/game.dart';
import 'package:kosa_kata_kita/data/store.dart';
import 'package:kosa_kata_kita/game/engine.dart';
import 'package:kosa_kata_kita/services/billing.dart';
import 'package:kosa_kata_kita/widgets/art.dart';
import 'widget_test.dart' show button, touch, boundary, shot, loadPreviewFonts;

const _weekly = 'k3_mahkota';

PurchaseDetails _event(PurchaseStatus status, [String id = '']) =>
    PurchaseDetails(
      productID: id,
      status: status,
      transactionDate: null,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: id.isEmpty ? '' : 'receipt',
        source: 'google_play',
      ),
    );

class _Play implements InAppPurchase {
  final updates = StreamController<List<PurchaseDetails>>.broadcast();
  final launched = <String>[];
  @override
  Stream<List<PurchaseDetails>> get purchaseStream => updates.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    final products = <ProductDetails>[];
    for (final id in ids) {
      final sub = id == _weekly;
      final price = Billing.packs[id]?.$2 ?? 29000;
      final label = 'Rp${price ~/ 1000}.000';
      products.addAll(
        GooglePlayProductDetails.fromProductDetails(
          ProductDetailsWrapper(
            title: id,
            name: id,
            description: id,
            productId: id,
            productType: sub ? ProductType.subs : ProductType.inapp,
            oneTimePurchaseOfferDetails: sub
                ? null
                : OneTimePurchaseOfferDetailsWrapper(
                    formattedPrice: label,
                    priceAmountMicros: price * 1000000,
                    priceCurrencyCode: 'IDR',
                  ),
            subscriptionOfferDetails: sub
                ? [
                    SubscriptionOfferDetailsWrapper(
                      basePlanId: 'mingguan',
                      offerTags: const [],
                      offerIdToken: 'weekly',
                      pricingPhases: [
                        PricingPhaseWrapper(
                          billingCycleCount: 0,
                          billingPeriod: 'P1W',
                          formattedPrice: label,
                          priceAmountMicros: price * 1000000,
                          priceCurrencyCode: 'IDR',
                          recurrenceMode: RecurrenceMode.infiniteRecurring,
                        ),
                      ],
                    ),
                  ]
                : null,
          ),
        ),
      );
    }
    return ProductDetailsResponse(productDetails: products, notFoundIDs: []);
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    if (autoConsume) throw StateError("autoConsume");
    launched.add(purchaseParam.productDetails.id);
    return true;
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    launched.add(purchaseParam.productDetails.id);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Orders extends Account {
  int verified = 0;
  @override
  Future<Json> request(String path, [Json? body]) async {
    if (path == 'billing/intent') {
      return {'productId': body!['productId'], 'accountId': 'user'};
    }
    if (path == 'billing/verify') {
      verified++;
      return {
        'granted': true,
        'productId': body!['productId'],
        'state': {'userId': 'phone'},
      };
    }
    throw StateError(path);
  }
}

void main() {
  setUpAll(loadPreviewFonts);
  final levels = Level.load(File('assets/data/levels.json').readAsStringSync());
  late Game game;
  late _Play play;
  late _Orders api;
  late Billing billing;
  var owned = <PurchaseDetails>[];
  setUp(() async {
    owned = [];
    play = _Play();
    api = _Orders();
    game = Game(levels, Store(null))..account = api;
    game.sync = Sync('phone', game.store, (path, [op]) async {
      if (path != 'state') throw StateError(path);
      final progress = Progress(levels, practice: true)
        ..coins = 5 + 25 * api.verified;
      return {
        'protocol': 1,
        'serverNow': DateTime.now().millisecondsSinceEpoch,
        'userId': 'phone',
        'progress': progress.toJson()..remove('economy'),
        'economy': {
          ...progress.toJson()['economy'] as Json,
          'crownUntil': 0,
          'adFree': false,
          'freeSpin': false,
        },
        'billing': {
          'ready': true,
          'productId': _weekly,
          'oneTimeProducts': Billing.packs.keys.toList(),
        },
      };
    }, levels);
    await game.act();
  });
  tearDown(() async {
    await play.updates.close();
    api.close();
  });

  for (final sku in [_weekly, ...Billing.packs.keys]) {
    testWidgets(
      'Kembali dari checkout $sku mengaktifkan tombol dan bisa dibuka ulang',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(390, 844);
        addTearDown(t.view.reset);
        await t.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData.dark(),
              home: Universe(
                game,
                false,
                billingFactory: (g, n) =>
                    billing = Billing.simulated(g, n, play, () async => owned),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        await billing.query();
        await touch(t, 'Pengaturan');
        await touch(t, 'Toko');
        final sub = sku == _weekly;
        await touch(t, sub ? 'Lihat Paket Mahkota' : 'Beli Koin K');
        Finder buy() => sub
            ? button('Berlangganan')
            : button('Beli').at(Billing.packs.keys.toList().indexOf(sku));
        for (var i = 0; i < 3; i++) {
          await t.pump(const Duration(milliseconds: 350));
          expect(t.widget<Press>(buy()).tap, isNotNull);
          await t.ensureVisible(buy());
          await t.tap(buy());
          await t.pumpAndSettle();
          expect(billing.waiting, true);
          expect(play.launched.last, sku);
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
          if (i == 0) play.updates.add([_event(PurchaseStatus.canceled)]);
          await t.pump();
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          if (i == 1) play.updates.add([_event(PurchaseStatus.canceled, sku)]);
          await t.pump();
          if (i == 2) await t.pump(const Duration(seconds: 1));
          await t.pumpAndSettle();
          expect(billing.waiting, false);
          expect(t.widget<Press>(buy()).tap, isNotNull);
          expect(find.text('Memeriksa Google Play'), findsNothing);
          expect(api.verified, 0);
          expect(game.p.coins, 5);
        }
        expect(play.launched, [sku, sku, sku]);
        if (sub || sku == 'k3_koin_25') {
          await shot(t, sub ? '807-mahkota' : '807-koin');
        }
        await t.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'Pesanan terlambat harus melewati server, kembali sendiri tidak memberi hadiah',
    (t) async {
      final notices = <String?>[];
      billing = Billing.simulated(
        game,
        (msg, sku) => notices.add(sku ?? msg),
        play,
        () async => owned,
      );
      await billing.query();
      await billing.start(sku: 'k3_koin_25');
      billing.lifecycle(false);
      owned = [_event(PurchaseStatus.purchased, 'k3_koin_25')];
      billing.lifecycle(true);
      await t.pump(const Duration(seconds: 1));
      expect(api.verified, 1);
      expect(notices, ['k3_koin_25']);
      expect(game.p.coins, 30);
      await billing.start(sku: 'k3_koin_60');
      play.updates.add([_event(PurchaseStatus.error)]);
      await t.pump();
      expect(billing.waiting, false);
      expect(api.verified, 1);
      await billing.start(sku: 'k3_koin_60');
      play.updates.add([_event(PurchaseStatus.pending, 'k3_koin_60')]);
      await t.pump();
      expect(api.verified, 1);
      expect(game.p.coins, 30);
      billing.close();
    },
  );
}
