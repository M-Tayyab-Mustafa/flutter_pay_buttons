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
    amount: '10.00',
    status: PaymentItemStatus.final_price,
  ),
];

ApplePayButton _button({
  Widget? child,
  String? countryCode,
  String? currencyCode,
  FutureOr<void> Function(Map<String, dynamic>)? onPaymentResult,
  FutureOr<void> Function(Object)? onError,
}) => ApplePayButton(
  merchantId: 'merchant.flutter.test',
  merchantName: 'Test Merchant',
  amount: '10.00',
  paymentItems: _items,
  countryCode: countryCode,
  currencyCode: currencyCode,
  onPaymentResult: onPaymentResult ?? (_) {},
  onError: onError,
  child: child,
);

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

List<MethodCall> _mockSheet(
  WidgetTester tester, [
  Future<String> Function()? respond,
]) {
  const channel = MethodChannel('plugins.flutter.io/pay');
  final requests = <MethodCall>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    requests.add(call);
    return respond == null ? '{}' : respond();
  });
  return requests;
}

void main() {
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final label = find.text('Pay with Apple Pay');

  testWidgets('renders the default Apple Pay label and logo', (tester) async {
    await tester.pumpWidget(_app(_button()));
    expect(label, findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.getSize(find.byType(ApplePayButton)), const Size(252, 40));
    expect(
      tester.semantics.find(label),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
  });

  testWidgets('fits a narrow parent with enlarged text', (tester) async {
    await tester.pumpWidget(
      _app(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(width: 150, child: _button()),
        ),
      ),
    );
    expect(label, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports unsupported platforms before making a native call', (
    tester,
  ) async {
    final requests = _mockSheet(tester);
    final errors = <Object>[];
    await tester.pumpWidget(_app(_button(onError: errors.add)));

    await tester.tap(label);
    await tester.pump();
    expect(requests, isEmpty);
    expect(errors.single, isA<UnsupportedError>());
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('custom child uses the latest configuration', (tester) async {
    final requests = _mockSheet(tester);

    await tester.pumpWidget(_app(_button()));
    await tester.tap(label);
    await tester.pump();
    await tester.pumpWidget(
      _app(
        _button(
          countryCode: 'CA',
          currencyCode: 'CAD',
          child: const Text('Checkout'),
        ),
      ),
    );
    expect(label, findsNothing);
    expect(find.byType(SvgPicture), findsNothing);
    await tester.tap(find.text('Checkout'));
    await tester.pump();

    expect(requests.map((call) => call.method), [
      'showPaymentSelector',
      'showPaymentSelector',
    ]);
    final first = jsonDecode(
      requests.first.arguments['payment_profile'] as String,
    );
    expect(first['countryCode'], 'US');
    expect(first['currencyCode'], 'USD');
    final args = requests.last.arguments;
    final profile = jsonDecode(args['payment_profile'] as String);
    expect(profile['countryCode'], 'CA');
    expect(profile['currencyCode'], 'CAD');
    expect(profile['merchantIdentifier'], 'merchant.flutter.test');
    expect(profile['displayName'], 'Test Merchant');
    expect(args['payment_items'], [_items.single.toMap()]);
  }, variant: ios);

  testWidgets(
    'ignores repeat taps until the sheet and result callback finish',
    (tester) async {
      final sheet = Completer<String>();
      final processing = Completer<void>();
      final results = <Map<String, dynamic>>[];
      final requests = _mockSheet(tester, () => sheet.future);
      await tester.pumpWidget(
        _app(
          _button(
            onPaymentResult: (result) {
              results.add(result);
              return processing.future;
            },
          ),
        ),
      );

      await tester.tap(label);
      await tester.tap(label);
      await tester.pump();
      expect(requests, hasLength(1));
      expect(results, isEmpty);
      expect(
        tester.semantics.find(label),
        isSemantics(isEnabled: false, hasTapAction: false),
      );

      sheet.complete('{"transactionIdentifier":"test-id"}');
      await tester.pump();
      await tester.tap(label);
      await tester.pump();
      expect(requests, hasLength(1));
      expect(results, [
        {'transactionIdentifier': 'test-id'},
      ]);

      processing.complete();
      await tester.pumpAndSettle();
      await tester.tap(label);
      await tester.pump();
      expect(requests, hasLength(2));
      expect(results, hasLength(2));
    },
    variant: ios,
  );

  testWidgets('forwards platform errors and allows a retry', (tester) async {
    final errors = <Object>[];
    final results = <Map<String, dynamic>>[];
    var requests = 0;
    _mockSheet(tester, () async {
      if (++requests == 1) throw PlatformException(code: 'payment_failed');
      return '{"ok":true}';
    });
    await tester.pumpWidget(
      _app(_button(onPaymentResult: results.add, onError: errors.add)),
    );

    await tester.tap(label);
    await tester.pump();
    expect(
      errors.single,
      isA<PlatformException>().having((e) => e.code, 'code', 'payment_failed'),
    );
    expect(results, isEmpty);

    await tester.tap(label);
    await tester.pump();
    expect(results, [
      {'ok': true},
    ]);
    expect(errors, hasLength(1));
  }, variant: ios);

  testWidgets('keeps callbacks tied to the order that opened the sheet', (
    tester,
  ) async {
    final sheet = Completer<String>();
    _mockSheet(tester, () => sheet.future);
    final errors = <Object>[];
    final newOrder = <Map<String, dynamic>>[];
    final failed = StateError('Order confirmation failed');
    await tester.pumpWidget(
      _app(
        _button(
          onPaymentResult: (_) async => throw failed,
          onError: errors.add,
        ),
      ),
    );
    await tester.tap(label);
    await tester.pumpWidget(_app(_button(onPaymentResult: newOrder.add)));
    sheet.complete('{"id":1}');
    await tester.pumpAndSettle();
    expect(errors.single, same(failed));
    expect(newOrder, isEmpty);

    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(newOrder.single, {'id': 1});
  }, variant: ios);

  testWidgets('ignores a result received after disposal', (tester) async {
    final sheet = Completer<String>();
    final callbacks = <Object>[];
    final requests = _mockSheet(tester, () => sheet.future);
    await tester.pumpWidget(
      _app(_button(onPaymentResult: callbacks.add, onError: callbacks.add)),
    );
    await tester.tap(label);
    await tester.pump();
    expect(requests, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
    sheet.complete('{"ok":true}');
    await tester.pump();
    expect(callbacks, isEmpty);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('fallback diagnostics omit payment error details', (
    tester,
  ) async {
    _mockSheet(tester, () async {
      throw PlatformException(code: 'failed', message: 'sensitive payload');
    });
    await tester.pumpWidget(_app(_button()));
    final messages = <String?>[];
    final previousPrinter = debugPrint;
    try {
      debugPrint = (message, {wrapWidth}) => messages.add(message);
      await tester.tap(label);
      await tester.pumpAndSettle();
    } finally {
      debugPrint = previousPrinter;
    }
    expect(messages.join(), contains('PlatformException'));
    expect(messages.join(), isNot(contains('sensitive payload')));
  }, variant: ios);
}
