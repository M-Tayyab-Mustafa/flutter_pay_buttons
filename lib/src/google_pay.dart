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

/// Opens the Google Pay sheet on Android with direct or gateway tokenization.
class GooglePayButton extends _PayButton {
  /// Creates a customizable Google Pay button.
  const GooglePayButton({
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
    required this.totalPrice,
    this.isTesting = false,
    this.checkoutOption = CheckoutOption.lazy,
    this.apiVersion,
    this.apiVersionMinor,
    this.allowedCardNetworks,
    this.billingAddressRequired = false,
    this.billingAddressFormat,
    this.phoneNumberRequired = false,
    this.tokenizationSpecificationType = TokenizationSpecificationType.direct,
    this.tokenizationSpecificationParameters,
    this.publicKey,
    this.transactionInfoStatus,
  }) : assert(
         tokenizationSpecificationType !=
                 TokenizationSpecificationType.paymentGateway ||
             tokenizationSpecificationParameters != null,
         'Gateway tokenization requires tokenizationSpecificationParameters.',
       );

  /// Use the Google Pay test environment. Defaults to production.
  final bool isTesting;

  /// Google Pay API version. Defaults to 2.
  final int? apiVersion;

  /// Minor API version. Defaults to 0.
  final int? apiVersionMinor;

  /// Accepted card networks, such as VISA and MASTERCARD.
  final List<String>? allowedCardNetworks;

  /// Whether to request a billing address.
  final bool billingAddressRequired;

  /// Billing address format, such as FULL or MIN.
  final String? billingAddressFormat;

  /// Whether to request a phone number with the billing address.
  final bool phoneNumberRequired;

  /// Determines whether to use [publicKey] or gateway parameters.
  final TokenizationSpecificationType tokenizationSpecificationType;

  /// Gateway-specific settings, required for payment gateway tokenization.
  final Map<String, dynamic>? tokenizationSpecificationParameters;

  /// Public key required for direct tokenization.
  final String? publicKey;

  /// Status of [totalPrice] when [paymentItems] has no total item.
  final TransactionInfoStatus? transactionInfoStatus;

  /// Transaction total. Keep this consistent with the total in [paymentItems],
  /// which takes precedence on Android.
  final String totalPrice;

  /// Controls the checkout action shown on the sheet.
  final CheckoutOption checkoutOption;

  @override
  PayProvider get _provider => PayProvider.google_pay;

  @override
  String get _label => 'Pay with Google Pay';

  @override
  Widget get _logo => const SvgPicture(
    SvgStringLoader(_googleLogo),
    width: 22,
    height: 22,
    excludeFromSemantics: true,
  );

  Map<String, dynamic> get _tokenizationParameters {
    if (tokenizationSpecificationType ==
        TokenizationSpecificationType.paymentGateway) {
      final parameters = tokenizationSpecificationParameters;
      if (parameters == null || parameters.isEmpty) {
        throw ArgumentError(
          'Gateway tokenization requires gateway parameters.',
        );
      }
      return parameters;
    }
    if (publicKey == null || publicKey!.trim().isEmpty) {
      throw ArgumentError('Direct tokenization requires a publicKey.');
    }
    return {'protocolVersion': 'ECv2', 'publicKey': publicKey};
  }

  @override
  Map<String, dynamic> get _paymentData => {
    'environment': isTesting ? 'TEST' : 'PRODUCTION',
    'apiVersion': apiVersion ?? 2,
    'apiVersionMinor': apiVersionMinor ?? 0,
    'allowedPaymentMethods': [
      {
        'type': 'CARD',
        'parameters': {
          'allowedAuthMethods': const ['PAN_ONLY', 'CRYPTOGRAM_3DS'],
          'allowedCardNetworks':
              allowedCardNetworks ??
              const [
                'MASTERCARD',
                'VISA',
                'AMEX',
                'DISCOVER',
                'INTERAC',
                'JCB',
              ],
          'assuranceDetailsRequired': true,
          'billingAddressRequired': billingAddressRequired,
          'billingAddressParameters': {
            'format': billingAddressFormat ?? 'FULL',
            'phoneNumberRequired': phoneNumberRequired,
          },
        },
        'tokenizationSpecification': {
          'type': tokenizationSpecificationType.value,
          'parameters': _tokenizationParameters,
        },
      },
    ],
    'transactionInfo': {
      'currencyCode': currencyCode ?? 'USD',
      // A currency can be used in more than one country.
      if (countryCode != null || currencyCode == null || currencyCode == 'USD')
        'countryCode': countryCode ?? 'US',
      'totalPriceStatus':
          (transactionInfoStatus ?? TransactionInfoStatus.statusFinal).value,
      'totalPrice': totalPrice,
      'checkoutOption': checkoutOption.value,
    },
    'merchantInfo': {'merchantId': merchantId, 'merchantName': merchantName},
  };

  @override
  State<GooglePayButton> createState() => _PayButtonState<GooglePayButton>();
}

const _googleLogo = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#4285F4" transform="translate(0.17,0.17)" d="M23.7 12.25c0-.85-.07-1.67-.21-2.45H12v4.6h6.25c-.3 1.5-1.15 2.77-2.48 3.63v2.95h4.05c2.34-2.17 3.88-5.35 3.88-8.73z"/>
  <path fill="#34A853" d="M12 24c3.24 0 5.96-1.07 7.95-2.91l-3.87-2.81c-1.08.73-2.47 1.16-4.08 1.16-3.14 0-5.8-2.12-6.75-4.97H1.26v3.1C3.23 21.3 7.31 24 12 24z"/>
  <path fill="#FBBC05" d="M5.25 14.47a7.97 7.97 0 0 1 0-4.94V6.43H1.26a12.02 12.02 0 0 0 0 11.14l3.99-3.1z"/>
  <path fill="#EA4335" d="M12 4.77c1.76 0 3.35.61 4.6 1.81l3.43-3.43C17.94 1.2 15.24 0 12 0 7.31 0 3.23 2.7 1.26 6.43l3.99 3.1C6.2 6.89 8.86 4.77 12 4.77z"/>
</svg>
''';
