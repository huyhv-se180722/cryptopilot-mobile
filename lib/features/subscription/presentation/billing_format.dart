import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../domain/billing.dart';

/// VND has no minor unit on screen: whole dong, grouped (as the web).
String vnd(String amount) => '${formatDecimal(amount, 0)} ₫';

/// A day in the app's locale (English), never the device's.
String billingDay(DateTime at) =>
    DateFormat('d MMM yyyy', 'en').format(at.toLocal());

String billingTime(DateTime at) =>
    DateFormat('d MMM yyyy HH:mm', 'en').format(at.toLocal());

String gatewayName(AppLocalizations l, GatewayCode code) => switch (code) {
  GatewayCode.sepay => l.billingGatewaySepay,
  GatewayCode.momo => l.billingGatewayMomo,
  GatewayCode.vnpay => l.billingGatewayVnpay,
};

String orderTypeName(AppLocalizations l, OrderType type) => switch (type) {
  OrderType.newPlan => l.billingTypeNew,
  OrderType.renew => l.billingTypeRenew,
  OrderType.upgrade => l.billingTypeUpgrade,
};

String orderStatusName(AppLocalizations l, OrderStatus status) =>
    switch (status) {
      OrderStatus.pending => l.billingStatusPending,
      OrderStatus.paid => l.billingStatusPaid,
      OrderStatus.failed => l.billingStatusFailed,
      OrderStatus.expired => l.billingStatusExpired,
    };

/// The word carries the state; the colour only repeats it.
Color orderStatusColor(BuildContext context, OrderStatus status) {
  final cp = context.cp;
  return switch (status) {
    OrderStatus.pending => cp.warning,
    OrderStatus.paid => cp.positive,
    OrderStatus.failed => cp.negative,
    OrderStatus.expired => cp.muted,
  };
}

/// The billing refusals come back as MSG43 with a code of their own; the
/// code says what happened, so its text is shown instead of the generic
/// message (as the web's `billingErrorText`). MSG61 names the order waiting.
String billingFailureText(AppLocalizations l, ApiFailure failure) {
  if (failure case ProblemFailure(:final code)) {
    switch (code) {
      case 'SUBSCRIPTION_DOWNGRADE_REFUSED':
        return l.billingErrorDowngrade;
      case 'PACKAGE_NOT_ON_SALE':
        return l.billingErrorNotOnSale;
      case 'PAYMENT_GATEWAY_DISABLED':
        return l.billingErrorGatewayOff;
      case 'PAYMENT_GATEWAY_UNAVAILABLE':
        return l.billingErrorGatewayDown;
    }
  }
  return failureText(l, failure);
}

/// The order an `ORDER_ALREADY_PENDING` refusal names, if any.
String? pendingOrderOf(ApiFailure failure) {
  if (failure case ProblemFailure(:final problem)
      when problem.code == 'ORDER_ALREADY_PENDING' &&
          problem.messageArgs.isNotEmpty) {
    final code = problem.messageArgs.first.trim();
    return code.isEmpty ? null : code;
  }
  return null;
}
