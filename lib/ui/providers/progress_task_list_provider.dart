import 'package:flutter/material.dart';
import 'package:task_manager_app/data/models/task_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class ProgressTaskListProvider extends ChangeNotifier {
  bool _getProgressTaskListInProgress = false;
  List<TaskModel> _progressTaskList = [];
  String _errorMessage = '';
  bool get getProgressTaskListInProgress => _getProgressTaskListInProgress;
  List<TaskModel> get progressTaskList => _progressTaskList;
  String get errorMessage => _errorMessage;

  void _setLoading(bool isLoading) {
    _getProgressTaskListInProgress = isLoading;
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

  Future<void> getProgressTaskList() async {
    _setLoading(true);
    _clearError();

    try {
      final NetworkResponse response = await NetworkCaller.getRequest(
        Urls.progressTasksUrl,
      );

      if (response.isSuccess) {
        List<TaskModel> list = [];
        for (Map<String, dynamic> jsonData in response.body['data']) {
          list.add(TaskModel.fromJson(jsonData));
        }
        _progressTaskList = list;
      } else {
        _setError(response.errorMessage);
      }
    } catch (e) {
      _setError('Failed to load progress tasks. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshTaskList() async {
    await getProgressTaskList();
  }

  void clearTaskList() {
    _progressTaskList = [];
    notifyListeners();
  }

  void reset() {
    _getProgressTaskListInProgress = false;
    _progressTaskList = [];
    _errorMessage = '';
    notifyListeners();
  }
}
