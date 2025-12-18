import 'package:flutter/material.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class SignUpProvider extends ChangeNotifier {
  bool _signUpInProgress = false;
  bool get signUpInProgress => _signUpInProgress;
  void setSignUpProgress(bool value) {
    _signUpInProgress = value;
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
    required String password,
  }) async {
    _signUpInProgress = true;
    notifyListeners();

    try {
      Map<String, dynamic> requestBody = {
        "email": email.trim(),
        "firstName": firstName.trim(),
        "lastName": lastName.trim(),
        "mobile": mobile.trim(),
        "password": password.trim(),
      };

      NetworkResponse response = await NetworkCaller.postRequest(
        Urls.registrationUrl,
        body: requestBody,
      );

      _signUpInProgress = false;
      notifyListeners();

      return response.isSuccess;
    } catch (e) {
      _signUpInProgress = false;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    _signUpInProgress = false;
    notifyListeners();
  }
}
