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

/// The checkout action shown by Google Pay.
enum CheckoutOption {
  /// Let Google Pay choose the action.
  lazy('DEFAULT'),

  /// Show the immediate purchase action for a final total.
  immediate('COMPLETE_IMMEDIATE_PURCHASE');

  /// Google Pay configuration value.
  final String value;

  const CheckoutOption(this.value);
}

/// Determines how Google Pay tokenizes card data.
enum TokenizationSpecificationType {
  /// Use the configured payment gateway.
  paymentGateway('PAYMENT_GATEWAY'),

  /// Use the merchant's public key.
  direct('DIRECT');

  /// Google Pay configuration value.
  final String value;

  const TokenizationSpecificationType(this.value);
}

/// Status of the Google Pay transaction total.
enum TransactionInfoStatus {
  /// The total is final.
  statusFinal('FINAL'),

  /// The total is an estimate and may change.
  statusPending('ESTIMATED');

  /// Google Pay configuration value.
  final String value;

  const TransactionInfoStatus(this.value);
}
