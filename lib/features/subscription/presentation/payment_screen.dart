import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/web/web_links.dart';
import '../domain/billing.dart';
import 'billing_routes.dart';

/// What the payment page may do with a navigation.
enum PaymentNavigation { allow, block }

/// Builds the gateway page for [checkout]: every navigation is asked of
/// [decide] first; [onProgress] reports loading (0–100) and [onFailed] a
/// main page that did not load.
typedef PaymentPageBuilder =
    Widget Function({
      required Checkout checkout,
      required PaymentNavigation Function(Uri address) decide,
      required ValueChanged<int> onProgress,
      required VoidCallback onFailed,
      required int attempt,
    });

/// The WebView of the gateway; tests put a stand-in here.
final paymentPageProvider = Provider<PaymentPageBuilder>(
  (_) =>
      ({
        required checkout,
        required decide,
        required onProgress,
        required onFailed,
        required attempt,
      }) => _GatewayWebView(
        key: ValueKey(attempt),
        checkout: checkout,
        decide: decide,
        onProgress: onProgress,
        onFailed: onFailed,
      ),
);

/// The gateway's payment page inside the app (D-166): a GET checkout opens
/// its address, a POST checkout (SePay) posts its signed fields as a form.
/// When the gateway sends the Trader back to the return address (D-147),
/// the page is left for SCR-31, which reads the order; the address itself
/// proves nothing. An app address (MoMo, a bank) opens outside the app.
/// Closing asks first: keep paying, check the result, or cancel the order
/// at its gateway (which the backend confirms there, DS-04b).
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({required this.created, super.key});

  final CreatedOrder created;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

enum _Leave { check, cancel }

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  int _progress = 0;
  bool _failed = false;
  bool _left = false;
  int _attempt = 0;

  String get _orderCode => widget.created.order.orderCode;

  void _goToResult(String orderCode, GatewayResult? result) {
    if (_left) return;
    _left = true;
    context.pushReplacement(BillingRoutes.resultOf(orderCode, result: result));
  }

  PaymentNavigation _decide(Uri address) {
    if (_left) return PaymentNavigation.block;
    final back = paymentReturnOf(address);
    if (back != null) {
      // A return for another order is still read as that order: the
      // backend answers only the caller's own orders.
      scheduleMicrotask(() {
        if (mounted) _goToResult(back.orderCode, back.result);
      });
      return PaymentNavigation.block;
    }
    if (address.scheme == 'http' || address.scheme == 'https') {
      return PaymentNavigation.allow;
    }
    if (address.scheme == 'about' || address.scheme == 'data') {
      return PaymentNavigation.allow;
    }
    // A wallet or banking app: it is the Trader's to open; the order is
    // read when they come back and close this page.
    unawaited(ref.read(webLinksProvider).openAddress(address.toString()));
    return PaymentNavigation.block;
  }

  Future<void> _close() async {
    final l = AppLocalizations.of(context);
    final choice = await showDialog<_Leave>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.billingLeaveTitle),
        content: Text(l.billingLeaveBody),
        actions: [
          TextButton(
            key: const Key('billing-leave-stay'),
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l.billingLeaveStay),
          ),
          TextButton(
            key: const Key('billing-leave-cancel'),
            onPressed: () => Navigator.of(dialog).pop(_Leave.cancel),
            child: Text(l.billingLeaveCancel),
          ),
          FilledButton(
            key: const Key('billing-leave-check'),
            onPressed: () => Navigator.of(dialog).pop(_Leave.check),
            child: Text(l.billingLeaveCheck),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    _goToResult(
      _orderCode,
      choice == _Leave.cancel ? GatewayResult.cancelled : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final page = ref.watch(paymentPageProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            key: const Key('billing-payment-close'),
            tooltip: l.billingClosePayment,
            icon: const Icon(Icons.close),
            onPressed: () => unawaited(_close()),
          ),
          title: Text(l.billingPaymentTitle),
          bottom: _progress < 100 && !_failed
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    minHeight: 2,
                  ),
                )
              : null,
        ),
        body: _failed
            ? Padding(
                key: const Key('billing-payment-failed'),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.billingPageFailed,
                      style: TextStyle(color: cp.muted),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _failed = false;
                        _progress = 0;
                        _attempt++;
                      }),
                      child: Text(l.commonRetry),
                    ),
                  ],
                ),
              )
            : page(
                checkout: widget.created.checkout,
                decide: _decide,
                attempt: _attempt,
                onProgress: (value) {
                  if (mounted && value != _progress) {
                    setState(() => _progress = value);
                  }
                },
                onFailed: () {
                  if (mounted) setState(() => _failed = true);
                },
              ),
      ),
    );
  }
}

class _GatewayWebView extends StatefulWidget {
  const _GatewayWebView({
    required this.checkout,
    required this.decide,
    required this.onProgress,
    required this.onFailed,
    super.key,
  });

  final Checkout checkout;
  final PaymentNavigation Function(Uri address) decide;
  final ValueChanged<int> onProgress;
  final VoidCallback onFailed;

  @override
  State<_GatewayWebView> createState() => _GatewayWebViewState();
}

class _GatewayWebViewState extends State<_GatewayWebView> {
  late final WebViewController _web = WebViewController();

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    // The gateways' pages need scripts (QR, bank list, wallet hand-off).
    await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _web.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) {
          final address = Uri.tryParse(request.url);
          if (address == null) return NavigationDecision.prevent;
          return widget.decide(address) == PaymentNavigation.allow
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        onProgress: widget.onProgress,
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) widget.onFailed();
        },
      ),
    );
    final checkout = widget.checkout;
    if (checkout.post) {
      // The fields are signed by the backend: sent exactly as given.
      final form = Uri(queryParameters: checkout.fields).query;
      await _web.loadRequest(
        checkout.url,
        method: LoadRequestMethod.post,
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: utf8.encode(form),
      );
    } else {
      await _web.loadRequest(checkout.url);
    }
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _web);
}
