# Flutter Pay Buttons

[![pub package](https://img.shields.io/pub/v/flutter_pay_buttons.svg)](https://pub.dev/packages/flutter_pay_buttons)
[![license](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

Add a customizable **Apple Pay** button on iOS or **Google Pay** button on Android. The buttons open the native payment sheet through [`pay`](https://pub.dev/packages/pay) and return payment data to your app. Your backend or gateway handles the charge.

## Install

```yaml
dependencies:
  flutter_pay_buttons: ^0.0.6
```

Run `flutter pub get`. Import the package once to access both buttons and the payment types.

```dart
import 'package:flutter_pay_buttons/flutter_pay_buttons.dart';
```

The library requires Dart 3.8.1 and Flutter 3.32 or newer. It supports `pay` 3.3 and 4.x. The [example app](example/lib/main.dart) uses `pay` 4.x, which requires Flutter 3.44 or newer, Android Gradle Plugin 9 and Java 17. Apps still using the older Android toolchain can constrain `pay` to `^3.3.0`.

## Set the total once

Use the same amount in the payment summary and the button. These examples share a final total and two callbacks.

```dart
const total = '49.99';
const items = [
  PaymentItem(
    label: 'Example Store',
    amount: total,
    status: PaymentItemStatus.final_price,
    type: PaymentItemType.total,
  ),
];

Future<void> handleResult(Map<String, dynamic> result) async {
  // Send the payment data to your backend and await its response.
  // Confirm the order only after the payment processor accepts the charge.
}

void handleError(Object error) {
  // Show cancellation or retry feedback without logging payment data.
}
```

For additional line items, use `type: PaymentItemType.item` and put the total last. On Android the first item of type `total` determines the amount and status, overriding `totalPrice` and `transactionInfoStatus`. Apple Pay uses the last summary entry. The Apple Pay `amount` parameter is a reference value.

## Apple Pay on iOS

Enable Apple Pay for the app in Xcode and select your registered merchant identifier. Replace the sample ID with the same identifier.

```dart
ApplePayButton(
  merchantId: 'merchant.com.example',
  merchantName: 'Example Store',
  amount: total,
  countryCode: 'US',
  currencyCode: 'USD',
  paymentItems: items,
  onPaymentResult: handleResult,
  onError: handleError,
)
```

Use `merchantCapabilities`, `supportedNetworks`, `requiredBillingContactFields` and `requiredShippingContactFields` to customize the request. Each accepts a list of strings, such as `['visa', 'masterCard']` for networks or `['emailAddress']` for contact fields.

## Google Pay on Android

This example uses the test environment and an example gateway. Replace the sample merchant and gateway settings before going live. The default for `isTesting` is `false`.

```dart
GooglePayButton(
  isTesting: true,
  merchantId: '01234567890123456789',
  merchantName: 'Example Store',
  totalPrice: total,
  countryCode: 'US',
  currencyCode: 'USD',
  tokenizationSpecificationType: TokenizationSpecificationType.paymentGateway,
  tokenizationSpecificationParameters: const {
    'gateway': 'example',
    'gatewayMerchantId': 'exampleGatewayMerchantId',
  },
  paymentItems: items,
  onPaymentResult: handleResult,
  onError: handleError,
)
```

- For direct tokenization, omit the gateway settings and pass `publicKey`. This is the default tokenization mode.
- Supply `countryCode` independently from `currencyCode`. The default USD configuration uses US. For other currencies the country is omitted unless supplied. Check the [Google Pay transaction requirements](https://developers.google.com/pay/api/android/reference/request-objects#TransactionInfo) for your processing country.
- Use `allowedCardNetworks`, `billingAddressRequired`, `billingAddressFormat` and `phoneNumberRequired` to configure card and billing details.
- Use `CheckoutOption.immediate` only with a final total. `TransactionInfoStatus.statusPending` sends `ESTIMATED` when no total item overrides it.

## Results and errors

Show the button for the current platform. Unsupported providers report an `UnsupportedError` on tap. Both buttons ignore additional taps while a payment sheet or asynchronous callback is active. Keep the initiating button mounted until its result arrives. Removing a button discards its result and leaves the native sheet active until the user completes or cancels it.

`onPaymentResult` receives the payment data once. The optional `onError` receives configuration errors, platform errors and exceptions thrown by the result handler. A user cancellation is a `PlatformException` with code `paymentCanceled`. Import `package:flutter/services.dart` to inspect that code. If backend confirmation fails, check the order status before retrying.

## Appearance

| Option | Default behavior |
| --- | --- |
| `width`, `height` | 220 × 40 logical pixels. Explicit widths must be at least 220. The button fits a narrower parent. |
| `margin` | 16 logical pixels on the left and right |
| `backgroundColor`, `cornersRadius` | Black background with a radius of 10 |
| `mainAxisAlignment`, `mainAxisSize` | Start alignment and minimum row size |
| `child` | Replaces the logo, label and decoration. The outer margin and payment tap handler remain active. |

See the [example setup](example/README.md) for platform-specific instructions.

## Author

[M-Tayyab-Mustafa](https://github.com/M-Tayyab-Mustafa) · [Email](mailto:m.tayyabmustafa.joiya@gmail.com)
