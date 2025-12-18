
import 'package:flutter/material.dart';
import 'package:task_manager_app/data/utils/network_utils.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class ForgotPasswordEmailProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMessage = '';
  String? _email;

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String? get email => _email;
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

  void setEmail(String email) {
    _email = email;
    notifyListeners();
  }

  Future<Map<String, dynamic>> sendOtpToEmail(String email) async {
    _setLoading(true);
    _clearError();
    _email = email;

    try {
      final url = Urls.recoverVerifyEmailUrl(email);
      final response = await NetworkUtils.getRequest(url);

      _setLoading(false);

      if (response['status'] == 'success') {
        return {
          'success': true,
          'message': 'OTP sent to your email',
          'email': email,
        };
      } else {
        _setError(response['error'] ?? 'Failed to send OTP');
        return {
          'success': false,
          'message': response['error'] ?? 'Failed to send OTP',
        };
      }
    } catch (e) {
      _setLoading(false);
      _setError('Failed to send OTP: ${e.toString()}');
      return {
        'success': false,
        'message': 'Failed to send OTP: ${e.toString()}',
      };
    }
  }
  void reset() {
    _isLoading = false;
    _errorMessage = '';
    _email = null;
    notifyListeners();
  }
}