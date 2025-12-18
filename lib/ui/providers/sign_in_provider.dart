import 'package:flutter/material.dart';
import 'package:task_manager_app/data/models/user_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';
import 'package:task_manager_app/ui/controllers/auth_controller.dart';

class SignInProvider extends ChangeNotifier {
  bool _signInProgress = false;
  bool _isPasswordVisible = false;
  bool get signInProgress => _signInProgress;
  bool get isPasswordVisible => _isPasswordVisible;

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void setSignInProgress(bool value) {
    _signInProgress = value;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    _signInProgress = true;
    notifyListeners();

    try {
      Map<String, dynamic> requestBody = {
        "email": email.trim(),
        "password": password,
      };

      final NetworkResponse response = await NetworkCaller.postRequest(
        Urls.loginUrl,
        body: requestBody,
      );

      if (response.isSuccess) {
        UserModel userModel = UserModel.fromJson(response.body['data']);
        String accessToken = response.body['token'];
        await AuthController.saveUserData(accessToken, userModel);
        _signInProgress = false;
        notifyListeners();
        return true;
      } else {
        _signInProgress = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _signInProgress = false;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _signInProgress = false;
    _isPasswordVisible = false;
    notifyListeners();
  }
}
