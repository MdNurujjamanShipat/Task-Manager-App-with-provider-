import 'package:flutter/material.dart';
import 'package:task_manager_app/ui/controllers/auth_controller.dart';

class SplashScreenProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMessage = '';
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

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

  Future<Map<String, dynamic>> checkAuthenticationStatus() async {
    _setLoading(true);
    _clearError();

    try {
      await Future.delayed(Duration(seconds: 2));
      bool isLoggedIn = await AuthController.isUserAlreadyLoggedIn();

      _setLoading(false);

      if (isLoggedIn) {
        await AuthController.getUserData();
        return {
          'success': true,
          'isAuthenticated': true,
          'message': 'User is authenticated',
        };
      } else {
        return {
          'success': true,
          'isAuthenticated': false,
          'message': 'User is not authenticated',
        };
      }
    } catch (e) {
      _setLoading(false);
      _setError('Failed to check authentication: ${e.toString()}');
      return {
        'success': false,
        'isAuthenticated': false,
        'message': 'Failed to check authentication: ${e.toString()}',
      };
    }
  }

  void reset() {
    _isLoading = false;
    _errorMessage = '';
    notifyListeners();
  }
}
