import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../data/auth_api.dart';
import '../domain/credentials_rules.dart';
import 'reset_password_controller.dart' show passwordsDifferCode;

@immutable
class RegisterState {
  const RegisterState({
    this.pending = false,
    this.fieldErrors = const {},
    this.failure,
    this.registeredEmail,
    this.resendPending = false,
    this.resendSent = false,
    this.resendFailure,
    this.resendWait = 0,
  });

  final bool pending;

  /// `displayName` / `email` / `password` / `confirmPassword` /
  /// `acceptsDisclaimer` → the message code under the field, or
  /// [passwordsDifferCode].
  final Map<String, String> fieldErrors;

  /// The failed call no field can carry.
  final ApiFailure? failure;

  /// Set once the account is created: the check-your-email step (MSG05).
  final String? registeredEmail;

  final bool resendPending;

  /// The verification link was asked again.
  final bool resendSent;

  /// The resend was refused, e.g. MSG46 over BR-65's limit.
  final ApiFailure? resendFailure;

  /// Seconds until the link may be asked again.
  final int resendWait;

  RegisterState copyWith({
    bool? pending,
    Map<String, String>? fieldErrors,
    ApiFailure? failure,
    bool clearFailure = false,
    String? registeredEmail,
    bool? resendPending,
    bool? resendSent,
    ApiFailure? resendFailure,
    bool clearResendFailure = false,
    int? resendWait,
  }) => RegisterState(
    pending: pending ?? this.pending,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: clearFailure ? null : failure ?? this.failure,
    registeredEmail: registeredEmail ?? this.registeredEmail,
    resendPending: resendPending ?? this.resendPending,
    resendSent: resendSent ?? this.resendSent,
    resendFailure: clearResendFailure
        ? null
        : resendFailure ?? this.resendFailure,
    resendWait: resendWait ?? this.resendWait,
  );
}

final registerControllerProvider =
    NotifierProvider.autoDispose<RegisterController, RegisterState>(
      RegisterController.new,
    );

/// The view model of SCR-02 (UC-01): checks the form as the server does,
/// creates the account (which is not signed in), then offers the
/// verification link again with the 60 s cooldown (SRS 3.2.2, BR-65).
class RegisterController extends Notifier<RegisterState> {
  static const resendCooldown = 60;

  Timer? _timer;

  @override
  RegisterState build() {
    ref.onDispose(() => _timer?.cancel());
    return const RegisterState();
  }

  /// The client mirror of `RegisterRequest`: the server stays the
  /// authority.
  static Map<String, String> check({
    required String displayName,
    required String email,
    required String password,
    required String confirm,
    required bool acceptsDisclaimer,
  }) {
    final name = displayName.trim();
    final address = email.trim();
    return {
      if (name.length < 2 || name.length > 50) 'displayName': 'MSG01',
      if (address.isEmpty)
        'email': 'MSG01'
      else if (address.length > 255 || !looksLikeEmail(address))
        'email': 'MSG02',
      if (password.isEmpty)
        'password': 'MSG01'
      else if (!PasswordRules(password).all)
        'password': 'MSG03',
      if (confirm.isEmpty)
        'confirmPassword': 'MSG01'
      else if (confirm != password)
        'confirmPassword': passwordsDifferCode,
      if (!acceptsDisclaimer) 'acceptsDisclaimer': 'MSG01',
    };
  }

  /// True when the account was created.
  Future<bool> submit({
    required String displayName,
    required String email,
    required String password,
    required String confirm,
    required bool acceptsDisclaimer,
  }) async {
    final errors = check(
      displayName: displayName,
      email: email,
      password: password,
      confirm: confirm,
      acceptsDisclaimer: acceptsDisclaimer,
    );
    state = state.copyWith(fieldErrors: errors, clearFailure: true);
    if (errors.isNotEmpty) return false;
    state = state.copyWith(pending: true);
    final address = email.trim();
    try {
      await ref
          .read(authApiProvider)
          .register(
            email: address,
            displayName: displayName.trim(),
            password: password,
            confirmPassword: confirm,
            acceptsDisclaimer: acceptsDisclaimer,
          );
      if (!ref.mounted) return false;
      state = state.copyWith(registeredEmail: address);
      return true;
    } on ApiFailure catch (failure) {
      if (ref.mounted) _show(failure);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(pending: false);
    }
  }

  void _show(ApiFailure failure) {
    if (failure is ProblemFailure) {
      if (failure.code == 'EMAIL_ALREADY_REGISTERED') {
        state = state.copyWith(
          fieldErrors: {'email': failure.problem.messageCode},
        );
        return;
      }
      final fields = failure.problem.fieldErrors;
      if (fields.isNotEmpty) {
        state = state.copyWith(
          fieldErrors: {
            for (final MapEntry(:key, :value) in fields.entries)
              key == 'confirmPasswordMatching' ? 'confirmPassword' : key: value,
          },
        );
        return;
      }
    }
    state = state.copyWith(failure: failure);
  }

  /// Asks the link again for the registered address; MSG05 whatever the
  /// address holds, MSG46 over the limit.
  Future<void> resend() async {
    final address = state.registeredEmail;
    if (address == null || state.resendPending || state.resendWait > 0) {
      return;
    }
    state = state.copyWith(
      resendPending: true,
      resendSent: false,
      clearResendFailure: true,
    );
    try {
      await ref.read(authApiProvider).resendVerification(address);
      if (!ref.mounted) return;
      state = state.copyWith(resendSent: true);
      _startCooldown();
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(resendFailure: failure);
    } finally {
      if (ref.mounted) state = state.copyWith(resendPending: false);
    }
  }

  void _startCooldown() {
    state = state.copyWith(resendWait: resendCooldown);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!ref.mounted || state.resendWait <= 1) {
        timer.cancel();
        if (ref.mounted) state = state.copyWith(resendWait: 0);
        return;
      }
      state = state.copyWith(resendWait: state.resendWait - 1);
    });
  }
}
