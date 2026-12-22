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

abstract class _PayButton extends StatefulWidget {
  const _PayButton({
    super.key,
    required this.merchantId,
    required this.merchantName,
    required this.paymentItems,
    required this.onPaymentResult,
    this.onError,
    this.countryCode,
    this.currencyCode,
    this.height,
    this.width,
    this.margin,
    this.backgroundColor,
    this.cornersRadius,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.min,
    this.child,
  }) : assert(width == null || width >= 220, 'Width must be at least 220.');

  /// Merchant identifier registered with the payment provider.
  final String merchantId;

  /// Merchant display name.
  final String merchantName;

  /// Payment summary, including the total to show in the payment sheet.
  final List<PaymentItem> paymentItems;

  /// Receives payment data once. Complete any asynchronous processing before
  /// returning to prevent another checkout from starting in the meantime.
  final FutureOr<void> Function(Map<String, dynamic> result) onPaymentResult;

  /// Called for configuration errors, cancellations, and failures during
  /// payment or result handling.
  final FutureOr<void> Function(Object error)? onError;

  /// Two-letter country code for the transaction.
  final String? countryCode;

  /// Three-letter currency code. Defaults to USD.
  final String? currencyCode;

  /// Height of the default button, in logical pixels. Defaults to 40.
  final double? height;

  /// Width of the default button. Defaults to the minimum width of 220.
  final double? width;

  /// Outer spacing. Defaults to 16 logical pixels on each horizontal side.
  final EdgeInsets? margin;

  /// Background of the default button. Defaults to black.
  final Color? backgroundColor;

  /// Corner radius of the default button. Defaults to 10.
  final double? cornersRadius;

  /// Horizontal alignment of the default logo and label.
  final MainAxisAlignment mainAxisAlignment;

  /// Horizontal sizing of the default logo and label.
  final MainAxisSize mainAxisSize;

  /// Replaces the default appearance while keeping the margin and tap handler.
  final Widget? child;

  PayProvider get _provider;
  Map<String, dynamic> get _paymentData;
  Widget get _logo;
  String get _label;
}

class _PayButtonState<T extends _PayButton> extends State<T> {
  // The native plugins have one pending result per platform, with no request ID.
  static final _busy = ValueNotifier(false);
  static const _googleResults = EventChannel(
    'plugins.flutter.io/pay/payment_result',
  );

  Pay? _client;

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _client = null;
  }

  Pay _createClient() {
    final provider = widget._provider;
    final configuration = PaymentConfiguration.fromJsonString(
      jsonEncode({'provider': provider.name, 'data': widget._paymentData}),
    );
    return Pay({provider: configuration});
  }

  Future<Map<String, dynamic>> _showSheet() async {
    final provider = widget._provider;
    if (kIsWeb ||
        supportedProviders[defaultTargetPlatform]?.contains(provider) != true) {
      throw UnsupportedError(
        '${provider.name} is unavailable on this platform.',
      );
    }

    final client = _client ??= _createClient();
    final items = widget.paymentItems;
    if (provider == PayProvider.apple_pay) {
      return client.showPaymentSelector(provider, items);
    }

    // Android acknowledges launch separately from the result. Disposing
    // the button does not cancel the native sheet, so keep its listener
    // until the first event or failure, even if this widget is removed.
    final events = StreamIterator(
      _googleResults.receiveBroadcastStream().cast<String>(),
    );
    try {
      final responses = await Future.wait<Object>([
        events.moveNext(),
        client.showPaymentSelector(provider, items),
      ], eagerError: true);
      if (responses.first == false) {
        throw StateError('Google Pay closed without a payment result.');
      }
      return jsonDecode(events.current) as Map<String, dynamic>;
    } finally {
      await events.cancel();
    }
  }

  Future<void> _pay() async {
    if (_busy.value) return;
    _busy.value = true;
    // Keep the callbacks associated with the order that opened the sheet.
    final order = widget;
    try {
      final result = await _showSheet();
      if (mounted) await order.onPaymentResult(result);
    } catch (error) {
      if (!mounted) return;
      if (order.onError != null) {
        await order.onError!(error);
      } else if (kDebugMode) {
        debugPrint('${order._label} failed (${error.runtimeType}).');
      }
    } finally {
      _busy.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.margin ?? const EdgeInsets.symmetric(horizontal: 16),
      child: ValueListenableBuilder<bool>(
        valueListenable: _busy,
        builder: (context, busy, child) => Semantics(
          button: true,
          enabled: !busy,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: busy ? null : _pay,
            child: child,
          ),
        ),
        child: widget.child ?? _defaultButton(),
      ),
    );
  }

  Widget _defaultButton() {
    return Container(
      height: widget.height ?? 40,
      width: widget.width ?? 220,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? const Color(0xFF000000),
        borderRadius: BorderRadius.circular(widget.cornersRadius ?? 10),
      ),
      child: Row(
        mainAxisSize: widget.mainAxisSize,
        mainAxisAlignment: widget.mainAxisAlignment,
        children: [
          Flexible(child: widget._logo),
          Flexible(
            flex: 4,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget._label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    wordSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
