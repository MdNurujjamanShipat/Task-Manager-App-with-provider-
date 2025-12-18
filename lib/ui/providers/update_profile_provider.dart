import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:task_manager_app/data/models/user_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';
import 'package:task_manager_app/ui/controllers/auth_controller.dart';

class UpdateProfileProvider extends ChangeNotifier {
  bool _updateProfileInProgress = false;
  String _errorMessage = '';
  XFile? _pickedImage;
  final ImagePicker _imagePicker = ImagePicker();

  bool get updateProfileInProgress => _updateProfileInProgress;
  String get errorMessage => _errorMessage;
  XFile? get pickedImage => _pickedImage;

  void _setLoading(bool loading) {
    _updateProfileInProgress = loading;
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

  void setPickedImage(XFile? image) {
    _pickedImage = image;
    notifyListeners();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (image != null) {
        final imageBytes = await image.readAsBytes();
        if (imageBytes.length > 100 * 1024) {
          // 100KB
          _setError('Image should be less than 100KB');
          return;
        }

        _pickedImage = image;
        _clearError();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to pick image: ${e.toString()}');
    }
  }

  String? validateFormData({
    required String firstName,
    required String lastName,
    required String mobile,
    String? password,
  }) {
    if (firstName.trim().isEmpty) {
      return 'Enter first name';
    }
    if (lastName.trim().isEmpty) {
      return 'Enter last name';
    }
    if (mobile.trim().isEmpty) {
      return 'Enter phone number';
    }
    if (password != null && password.isNotEmpty && password.length < 6) {
      return 'Enter a password at least 6 letters';
    }
    return null;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
    String? password,
  }) async {
    _setLoading(true);
    _clearError();

    final validationError = validateFormData(
      firstName: firstName,
      lastName: lastName,
      mobile: mobile,
      password: password,
    );

    if (validationError != null) {
      _setLoading(false);
      _setError(validationError);
      return {'success': false, 'message': validationError};
    }

    try {
      Map<String, dynamic> requestBody = {
        "email": email,
        "firstName": firstName.trim(),
        "lastName": lastName.trim(),
        "mobile": mobile.trim(),
      };

      if (password != null && password.isNotEmpty) {
        requestBody['password'] = password;
      }
      if (_pickedImage != null) {
        final Uint8List imageBytes = await _pickedImage!.readAsBytes();
        requestBody['photo'] = base64Encode(imageBytes);
      }

      final NetworkResponse response = await NetworkCaller.postRequest(
        Urls.updateProfileUrl,
        body: requestBody,
      );

      _setLoading(false);
      if (response.isSuccess) {
        requestBody['_id'] = AuthController.user!.id;
        await AuthController.updateUserData(UserModel.fromJson(requestBody));

        _pickedImage = null;
        notifyListeners();

        return {'success': true, 'message': 'Profile has been updated!'};
      } else {
        _setError(response.errorMessage);
        return {'success': false, 'message': response.errorMessage};
      }
    } catch (e) {
      _setLoading(false);
      _setError('Failed to update profile: ${e.toString()}');
      return {
        'success': false,
        'message': 'Failed to update profile: ${e.toString()}',
      };
    }
  }

  void clearImage() {
    _pickedImage = null;
    notifyListeners();
  }

  void reset() {
    _updateProfileInProgress = false;
    _errorMessage = '';
    _pickedImage = null;
    notifyListeners();
  }
}
