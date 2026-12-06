import '../domain/billing.dart';

/// The in-app pages of SCR-30…32 (T-160); the router builds them, every
/// other feature pushes [plans] instead of opening the web's `/subscription`.
abstract final class BillingRoutes {
  /// SCR-30.
  static const plans = '/subscription';

  /// SCR-32.
  static const history = '/subscription/payments';

  /// The gateway's payment page in a WebView; the created order is the
  /// route's `extra`.
  static const payment = '/subscription/pay';

  /// SCR-31: `?orderCode=` and SePay's `result`.
  static const result = '/subscription/payment-result';

  static String resultOf(String orderCode, {GatewayResult? result}) => Uri(
    path: BillingRoutes.result,
    queryParameters: {
      'orderCode': orderCode,
      if (result != null) 'result': result.name,
    },
  ).toString();
}
