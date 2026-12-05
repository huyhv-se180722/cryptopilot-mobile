import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../data/auth_api.dart';
import '../domain/credentials_rules.dart';
import 'reset_password_controller.dart' show passwordsDifferCode;

@immutable
class ChangePasswordState {
  const ChangePasswordState({
    this.pending = false,
    this.fieldErrors = const {},
    this.failure,
  });

  final bool pending;

  /// `currentPassword` / `newPassword` / `confirmPassword` → message code
  /// under the field, or [passwordsDifferCode].
  final Map<String, String> fieldErrors;
  final ApiFailure? failure;

  ChangePasswordState copyWith({
    bool? pending,
    Map<String, String>? fieldErrors,
    ApiFailure? failure,
    bool clearFailure = false,
  }) => ChangePasswordState(
    pending: pending ?? this.pending,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}

final changePasswordControllerProvider =
    NotifierProvider.autoDispose<ChangePasswordController, ChangePasswordState>(
      ChangePasswordController.new,
    );

/// The view model of the SCR-07 Security tab (UC-07, BR-02): a wrong
/// current password shows MSG08 under that field and keeps the session;
/// success ends the other sessions and this one stays signed in.
class ChangePasswordController extends Notifier<ChangePasswordState> {
  @override
  ChangePasswordState build() => const ChangePasswordState();

  /// True when the password was changed (MSG14).
  Future<bool> submit({
    required String current,
    required String password,
    required String confirm,
  }) async {
    final errors = <String, String>{
      if (current.isEmpty) 'currentPassword': 'MSG01',
      if (password.isEmpty)
        'newPassword': 'MSG01'
      else if (!PasswordRules(password).all)
        'newPassword': 'MSG03',
      if (confirm.isEmpty)
        'confirmPassword': 'MSG01'
      else if (confirm != password)
        'confirmPassword': passwordsDifferCode,
    };
    state = state.copyWith(fieldErrors: errors, clearFailure: true);
    if (errors.isNotEmpty) return false;
    state = state.copyWith(pending: true);
    try {
      await ref
          .read(passwordApiProvider)
          .changePassword(
            currentPassword: current,
            newPassword: password,
            confirmPassword: confirm,
          );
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
      if (failure.code == 'CURRENT_PASSWORD_INCORRECT') {
        state = state.copyWith(
          fieldErrors: {'currentPassword': failure.problem.messageCode},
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
}
