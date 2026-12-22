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

part of '../flutter_pay_buttons.dart';

/// Opens the Apple Pay sheet on iOS using the supplied payment summary.
class ApplePayButton extends _PayButton {
  /// Creates a customizable Apple Pay button.
  const ApplePayButton({
    super.key,
    super.height,
    super.width,
    super.margin,
    super.backgroundColor,
    super.cornersRadius,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.child,
    required super.merchantId,
    required super.merchantName,
    required super.paymentItems,
    required super.onPaymentResult,
    super.onError,
    super.countryCode,
    super.currencyCode,
    required this.amount,
    this.merchantCapabilities,
    this.supportedNetworks,
    this.requiredBillingContactFields,
    this.requiredShippingContactFields,
  });

  /// Reference total. Apple Pay uses the last entry in [paymentItems].
  final String amount;

  /// Merchant capabilities such as 3DS, debit, and credit.
  final List<String>? merchantCapabilities;

  /// Card networks accepted by the merchant.
  final List<String>? supportedNetworks;

  /// Billing contact fields to request, such as name and postalAddress.
  final List<String>? requiredBillingContactFields;

  /// Shipping contact fields to request, such as name and postalAddress.
  final List<String>? requiredShippingContactFields;

  @override
  PayProvider get _provider => PayProvider.apple_pay;

  @override
  String get _label => 'Pay with Apple Pay';

  @override
  Widget get _logo => const SvgPicture(
    SvgStringLoader(_appleLogo),
    width: 30,
    height: 30,
    excludeFromSemantics: true,
  );

  @override
  Map<String, dynamic> get _paymentData => {
    'merchantIdentifier': merchantId,
    'displayName': merchantName,
    'merchantCapabilities':
        merchantCapabilities ?? const ['3DS', 'debit', 'credit'],
    'supportedNetworks':
        supportedNetworks ?? const ['amex', 'visa', 'discover', 'masterCard'],
    'countryCode': countryCode ?? 'US',
    'currencyCode': currencyCode ?? 'USD',
    'requiredBillingContactFields': requiredBillingContactFields ?? const [],
    'requiredShippingContactFields': requiredShippingContactFields ?? const [],
  };

  @override
  State<ApplePayButton> createState() => _PayButtonState<ApplePayButton>();
}

const _appleLogo = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 847 1000">
  <path fill="#FFFFFF" d="M666.3 531.2c-0.4-85.3 69.8-126.3 73-128.3-39.8-58.1-101.6-66-123.5-66.8-52.6-5.3-102.5 30.9-129.2 30.9-26.7 0-68.1-30.1-111.9-29.3-57.6 0.8-111.4 33.4-141.2 84.6-60.1 104.1-15.3 258.1 42.8 342.6 28.3 40.8 61.9 86.5 106 84.8 42.5-1.7 58.5-27.5 109.8-27.5 51.3 0 65.3 27.5 110 26.7 45.6-0.8 74.6-41.7 102.8-82.5 32.2-47 45.4-92.4 45.8-94.7-1.1-0.5-88-33.8-88.4-134.5zM577.5 221.4c23.6-28.6 39.5-68.5 35.2-108.4-34 1.4-75.3 22.6-99.6 51.1-21.8 25.2-40.9 65.3-35.8 103.7 37.9 2.9 76.9-19.2 100.2-46.4z"/>
</svg>
''';
