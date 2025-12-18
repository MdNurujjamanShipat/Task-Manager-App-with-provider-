import 'package:flutter/material.dart';
import 'package:task_manager_app/data/utils/network_utils.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class ResetPasswordProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  String _errorMessage = '';
  String? _email;
  String? _otp;

  bool get isLoading => _isLoading;
  bool get obscureNewPassword => _obscureNewPassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  String get errorMessage => _errorMessage;
  String? get email => _email;
  String? get otp => _otp;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  void toggleNewPasswordVisibility() {
    _obscureNewPassword = !_obscureNewPassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void setSessionData(Map<String, dynamic> data) {
    _email = data['email']?.toString();
    _otp = data['otp']?.toString();
    notifyListeners();
  }

  String? validateSessionData() {
    if (_email == null || _email!.isEmpty || _otp == null || _otp!.isEmpty) {
      return 'Invalid session. Please try again.';
    }
    return null;
  }

  String? validatePasswords(String newPassword, String confirmPassword) {
    if (newPassword.isEmpty) {
      return 'Please enter new password';
    }
    if (newPassword.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (newPassword != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<Map<String, dynamic>> resetPassword(
    String newPassword,
    String confirmPassword,
  ) async {
    _setLoading(true);
    _clearError();
    final sessionError = validateSessionData();
    if (sessionError != null) {
      _setLoading(false);
      _setError(sessionError);
      return {'success': false, 'message': sessionError};
    }
    final passwordError = validatePasswords(newPassword, confirmPassword);
    if (passwordError != null) {
      _setLoading(false);
      _setError(passwordError);
      return {'success': false, 'message': passwordError};
    }

    try {
      final body = {
        'email': _email!,
        'OTP': _otp!,
        'password': newPassword.trim(),
      };

      final response = await NetworkUtils.postRequest(
        Urls.recoverResetPasswordUrl,
        body,
      );

      _setLoading(false);

      if (response['status'] == 'success') {
        return {'success': true, 'message': 'Password reset successfully'};
      } else {
        _setError(response['error'] ?? 'Failed to reset password');
        return {
          'success': false,
          'message': response['error'] ?? 'Failed to reset password',
        };
      }
    } catch (e) {
      _setLoading(false);
      _setError('Failed to reset password: ${e.toString()}');
      return {
        'success': false,
        'message': 'Failed to reset password: ${e.toString()}',
      };
    }
  }

  void reset() {
    _isLoading = false;
    _obscureNewPassword = true;
    _obscureConfirmPassword = true;
    _errorMessage = '';
    _email = null;
    _otp = null;
    notifyListeners();
  }
}
