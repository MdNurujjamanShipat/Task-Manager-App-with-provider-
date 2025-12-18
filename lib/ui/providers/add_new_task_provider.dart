
import 'package:flutter/material.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class AddNewTaskProvider extends ChangeNotifier {
  bool _addNewTaskInProgress = false;
  bool get addNewTaskInProgress => _addNewTaskInProgress;
  void setAddNewTaskProgress(bool value) {
    _addNewTaskInProgress = value;
    notifyListeners();
  }

  Future<bool> addNewTask({
    required String title,
    required String description,
  }) async {
    _addNewTaskInProgress = true;
    notifyListeners();

    try {
      Map<String, dynamic> requestBody = {
        "title": title.trim(),
        "description": description.trim(),
        "status": "New",
      };

      final NetworkResponse response = await NetworkCaller.postRequest(
        Urls.createNewTaskUrl,
        body: requestBody,
      );

      _addNewTaskInProgress = false;
      notifyListeners();

      return response.isSuccess;
    } catch (e) {
      _addNewTaskInProgress = false;
      notifyListeners();
      return false;
    }
  }
  void reset() {
    _addNewTaskInProgress = false;
    notifyListeners();
  }
}