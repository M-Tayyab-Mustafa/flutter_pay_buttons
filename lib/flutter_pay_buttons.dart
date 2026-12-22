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

/// Customizable Apple Pay and Google Pay buttons built on the pay plugin.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pay/pay.dart' hide ApplePayButton, GooglePayButton;

export 'package:pay/pay.dart' hide ApplePayButton, GooglePayButton;

part 'src/pay_button.dart';
part 'src/apple_pay.dart';
part 'src/google_pay.dart';
part 'utils/enums.dart';
