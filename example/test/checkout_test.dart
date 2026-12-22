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
import 'package:flutter_pay_buttons/flutter_pay_buttons.dart';
import 'package:flutter_pay_buttons_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows a single Google Pay test checkout on Android', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(ApplePayButton), findsNothing);
    final button = tester.widget<GooglePayButton>(find.byType(GooglePayButton));
    expect(button.isTesting, isTrue);
    expect(button.paymentItems.single.amount, button.totalPrice);
    expect(find.text('USD ${button.totalPrice}'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('shows a single Apple Pay checkout on iOS', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(GooglePayButton), findsNothing);
    final button = tester.widget<ApplePayButton>(find.byType(ApplePayButton));
    expect(button.paymentItems.last.amount, button.amount);
    expect(find.text('USD ${button.amount}'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
