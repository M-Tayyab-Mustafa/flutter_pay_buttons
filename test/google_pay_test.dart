// Copyright 2024 M-Tayyab-Mustafa
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_pay_buttons/flutter_pay_buttons.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _items = [
  PaymentItem(
    label: 'Total',
    amount: '12.50',
    status: PaymentItemStatus.final_price,
  ),
];

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

GooglePayButton _button({
  String? label,
  String? publicKey = 'test-public-key',
  String? currencyCode,
  FutureOr<void> Function(Map<String, dynamic>)? onPaymentResult,
  FutureOr<void> Function(Object)? onError,
}) => GooglePayButton(
  merchantId: 'test-id',
  merchantName: 'Test Shop',
  publicKey: publicKey,
  currencyCode: currencyCode,
  totalPrice: '12.50',
  paymentItems: _items,
  onPaymentResult: onPaymentResult ?? (_) {},
  onError: onError,
  child: label == null ? null : Text(label),
);

/// Android acknowledges launch immediately and delivers the result separately.
class _AndroidPay {
  static const channel = EventChannel('plugins.flutter.io/pay/payment_result');

  _AndroidPay(this.tester) {
    // Keep pay's cached asset future in this test's fake async zone.
    rootBundle.evict('packages/pay_platform_interface/pubspec.yaml');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      channel,
      MockStreamHandler.inline(
        onListen: (_, sink) {
          calls.add('listen');
          events = sink;
        },
        onCancel: (_) => calls.add('cancel'),
      ),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/pay'),
      (call) async {
        calls.add(call.method);
        requests.add(call);
        if (launchError != null) throw launchError!;
        return '{}';
      },
    );
  }

  final WidgetTester tester;
  late MockStreamHandlerEventSink events;
  final calls = <String>[];
  final requests = <MethodCall>[];
  PlatformException? launchError;

  // Broadcast cancellation can complete outside the widget test's fake clock.
  Future<void> settle() async {
    await tester.pump();
    await tester.runAsync(() async {});
    await tester.pumpAndSettle();
  }

  Map<String, dynamic> get profile =>
      jsonDecode(requests.last.arguments['payment_profile'] as String);
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  final pay = find.text('Pay with Google Pay');

  testWidgets('default Google Pay content fits a narrow parent at 2x text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(width: 150, child: _button()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(pay, findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not open Android channels on iOS', (tester) async {
    final native = _AndroidPay(tester);
    final errors = <Object>[];
    await tester.pumpWidget(_app(_button(onError: errors.add)));
    await tester.tap(pay);
    await native.settle();
    expect(native.calls, isEmpty);
    expect(errors.single, isA<UnsupportedError>());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('blocks competing taps until the result callback completes', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    final callback = Completer<void>();
    final results = <Map<String, dynamic>>[];
    final otherResults = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _button(
              label: 'First',
              onPaymentResult: (result) {
                results.add(result);
                return callback.future;
              },
            ),
            _button(label: 'Second', onPaymentResult: otherResults.add),
          ],
        ),
      ),
    );
    final first = find.text('First');
    final second = find.text('Second');
    await tester.tap(first);
    await native.settle();
    await tester.tap(first);
    await tester.tap(second);
    await native.settle();
    expect(native.calls, ['listen', 'showPaymentSelector']);
    expect(results, isEmpty);

    native.events.success('{"order":1}');
    native.events.success('{"order":2}');
    await native.settle();
    await tester.tap(first);
    await native.settle();
    expect(native.requests, hasLength(1));
    expect(results.single, {'order': 1});
    expect(otherResults, isEmpty);

    callback.complete();
    await native.settle();
    expect(native.calls.last, 'cancel');
    await tester.tap(second);
    await native.settle();
    expect(native.requests, hasLength(2));
    native.events.success('{"order":3}');
    await native.settle();
    expect(otherResults.single, {'order': 3});
  }, variant: android);

  testWidgets('uses the latest profile after switching to a gateway', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    await tester.pumpWidget(_app(_button()));
    await tester.tap(pay);
    await native.settle();
    final direct = native.profile;
    expect(direct['environment'], 'PRODUCTION');
    expect(direct['transactionInfo']['countryCode'], 'US');
    expect(direct['transactionInfo']['totalPriceStatus'], 'FINAL');
    expect(direct['allowedPaymentMethods'][0]['tokenizationSpecification'], {
      'type': 'DIRECT',
      'parameters': {'protocolVersion': 'ECv2', 'publicKey': 'test-public-key'},
    });
    expect(native.requests.single.arguments['payment_items'], [
      _items.single.toMap(),
    ]);
    native.events.success('{"order":1}');
    await native.settle();

    const parameters = {'gateway': 'example', 'gatewayMerchantId': 'test'};
    await tester.pumpWidget(
      _app(
        GooglePayButton(
          merchantId: 'new-id',
          merchantName: 'Updated Shop',
          totalPrice: '12.50',
          paymentItems: const [],
          transactionInfoStatus: TransactionInfoStatus.statusPending,
          isTesting: true,
          countryCode: 'DE',
          currencyCode: 'EUR',
          tokenizationSpecificationType:
              TokenizationSpecificationType.paymentGateway,
          tokenizationSpecificationParameters: parameters,
          onPaymentResult: (_) {},
        ),
      ),
    );
    await tester.tap(pay);
    await native.settle();
    final gateway = native.profile;
    expect(gateway['environment'], 'TEST');
    expect(gateway['merchantInfo']['merchantId'], 'new-id');
    expect(gateway['transactionInfo']['countryCode'], 'DE');
    expect(gateway['transactionInfo']['currencyCode'], 'EUR');
    expect(gateway['transactionInfo']['totalPriceStatus'], 'ESTIMATED');
    expect(gateway['allowedPaymentMethods'][0]['tokenizationSpecification'], {
      'type': 'PAYMENT_GATEWAY',
      'parameters': parameters,
    });
    native.events.success('{"order":2}');
    await native.settle();
  }, variant: android);

  testWidgets('checks the direct key before opening Android channels', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    final errors = <Object>[];
    await tester.pumpWidget(
      _app(_button(publicKey: null, onError: errors.add)),
    );
    await tester.tap(pay);
    await native.settle();
    expect(errors.single, isA<ArgumentError>());
    expect(native.calls, isEmpty);
  }, variant: android);

  testWidgets('does not infer a processing country from a currency', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    await tester.pumpWidget(_app(_button(currencyCode: 'EUR')));
    await tester.tap(pay);
    await native.settle();
    expect(native.profile['transactionInfo'], isNot(contains('countryCode')));
    native.events.success('{"order":1}');
    await native.settle();
  }, variant: android);

  testWidgets('rejects empty gateway settings without launching a sheet', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    final errors = <Object>[];
    await tester.pumpWidget(
      _app(
        GooglePayButton(
          merchantId: 'test-id',
          merchantName: 'Test Shop',
          paymentItems: _items,
          totalPrice: '12.50',
          tokenizationSpecificationType:
              TokenizationSpecificationType.paymentGateway,
          tokenizationSpecificationParameters: const {},
          onPaymentResult: (_) => fail('Unexpected payment result'),
          onError: errors.add,
        ),
      ),
    );
    await tester.tap(pay);
    await native.settle();
    expect(errors.single, isA<ArgumentError>());
    expect(native.calls, isEmpty);
  }, variant: android);

  testWidgets('launch failures and cancellations both allow retry', (
    tester,
  ) async {
    final native = _AndroidPay(tester)
      ..launchError = PlatformException(code: 'launchFailed');
    final errors = <Object>[];
    final results = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      _app(_button(onPaymentResult: results.add, onError: errors.add)),
    );
    await tester.tap(pay);
    await native.settle();
    expect(native.calls.last, 'cancel');

    native.launchError = null;
    await tester.tap(pay);
    await native.settle();
    native.events.error(code: 'paymentCanceled');
    await native.settle();
    expect(errors.cast<PlatformException>().map((e) => e.code), [
      'launchFailed',
      'paymentCanceled',
    ]);
    expect(native.calls.where((call) => call == 'cancel'), hasLength(2));
    expect(results, isEmpty);

    await tester.tap(pay);
    await native.settle();
    native.events.success('{"order":1}');
    await native.settle();
    expect(results.single, {'order': 1});
  }, variant: android);

  testWidgets('empty and malformed Android responses allow retry', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    final errors = <Object>[];
    final results = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      _app(_button(onPaymentResult: results.add, onError: errors.add)),
    );

    await tester.tap(pay);
    await native.settle();
    native.events.success('invalid json');
    await native.settle();
    expect(errors.single, isA<FormatException>());

    await tester.tap(pay);
    await native.settle();
    // A null envelope closes one native stream without closing the mock sink.
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _AndroidPay.channel.name,
      null,
      null,
    );
    await native.settle();
    expect(errors.last, isA<StateError>());
    expect(results, isEmpty);

    await tester.tap(pay);
    await native.settle();
    native.events.success('{"order":3}');
    await native.settle();
    expect(results.single, {'order': 3});
  }, variant: android);

  testWidgets('a disposed checkout cannot send its result to a new button', (
    tester,
  ) async {
    final native = _AndroidPay(tester);
    final results = <Map<String, dynamic>>[];
    await tester.pumpWidget(_app(_button(onPaymentResult: results.add)));
    await tester.tap(pay);
    await native.settle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(_app(_button(onPaymentResult: results.add)));
    await tester.tap(pay);
    await native.settle();
    expect(native.calls, ['listen', 'showPaymentSelector']);

    native.events.success('{"order":1}');
    await native.settle();
    expect(results, isEmpty);
    expect(native.calls.last, 'cancel');

    await tester.tap(pay);
    await native.settle();
    expect(native.requests, hasLength(2));
    native.events.success('{"order":2}');
    await native.settle();
    expect(results.single['order'], 2);
  }, variant: android);
}
