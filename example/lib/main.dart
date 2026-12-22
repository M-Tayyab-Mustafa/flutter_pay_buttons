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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pay_buttons/flutter_pay_buttons.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Pay Buttons',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF285C56)),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _merchant = 'Example Store';
  static const _total = '49.99';
  static const _items = [
    PaymentItem(
      label: _merchant,
      amount: _total,
      status: PaymentItemStatus.final_price,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    void showMessage(String message) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    void onResult(Map<String, dynamic> result) {
      // In a real checkout, send the result to your backend for processing.
      showMessage('Payment data received. This demo does not process charges.');
    }

    void onError(Object error) {
      final canceled =
          error is PlatformException && error.code == 'paymentCanceled';
      showMessage(
        canceled
            ? 'Payment canceled.'
            : 'Check your wallet and merchant setup.',
      );
    }

    final button = switch (defaultTargetPlatform) {
      TargetPlatform.iOS => ApplePayButton(
        merchantId: const String.fromEnvironment(
          'APPLE_MERCHANT_ID',
          defaultValue: 'merchant.com.example',
        ),
        merchantName: _merchant,
        amount: _total,
        paymentItems: _items,
        onPaymentResult: onResult,
        onError: onError,
      ),
      TargetPlatform.android => GooglePayButton(
        isTesting: true,
        merchantId: '01234567890123456789',
        merchantName: _merchant,
        tokenizationSpecificationType:
            TokenizationSpecificationType.paymentGateway,
        tokenizationSpecificationParameters: const {
          'gateway': 'example',
          'gatewayMerchantId': 'exampleGatewayMerchantId',
        },
        totalPrice: _total,
        paymentItems: _items,
        onPaymentResult: onResult,
        onError: onError,
      ),
      _ => const Text('Open this example on an iOS or Android device.'),
    };

    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_merchant, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('USD $_total', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 24),
                button,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
