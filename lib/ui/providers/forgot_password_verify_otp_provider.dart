
import 'package:flutter/material.dart';
import 'package:task_manager_app/data/utils/network_utils.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class ForgotPasswordVerifyOtpProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMessage = '';
  String? _email;
  String? _otp;
  bool get isLoading => _isLoading;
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

  void setEmail(String email) {
    _email = email;
    notifyListeners();
  }

  void setOtp(String otp) {
    _otp = otp;
    notifyListeners();
  }

  String? validateOtp(String otp) {
    if (otp.isEmpty) {
      return 'Please enter OTP';
    }
    if (otp.length != 6) {
      return 'Please enter 6-digit OTP';
    }
    return null;
  }
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    _setLoading(true);
    _clearError();
    _email = email;
    _otp = otp;
    final otpError = validateOtp(otp);
    if (otpError != null) {
      _setLoading(false);
      _setError(otpError);
      return {
        'success': false,
        'message': otpError,
      };
    }
    if (email.isEmpty) {
      _setLoading(false);
      _setError('Email not found');
      return {
        'success': false,
        'message': 'Email not found',
      };
    }

    try {
      final url = Urls.recoverVerifyOtpUrl(email, otp);
      final response = await NetworkUtils.getRequest(url);

      _setLoading(false);

      if (response['status'] == 'success') {
        return {
          'success': true,
          'message': 'OTP verified successfully',
          'email': email,
          'otp': otp,
        };
      } else {
        _setError(response['error'] ?? 'Invalid OTP');
        return {
          'success': false,
          'message': response['error'] ?? 'Invalid OTP',
        };
      }
    } catch (e) {
      _setLoading(false);
      _setError('Failed to verify OTP: ${e.toString()}');
      return {
        'success': false,
        'message': 'Failed to verify OTP: ${e.toString()}',
      };
    }
  }
  void reset() {
    _isLoading = false;
    _errorMessage = '';
    _email = null;
    _otp = null;
    notifyListeners();
  }
}