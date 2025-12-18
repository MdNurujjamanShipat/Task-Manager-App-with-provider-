
import 'package:flutter/material.dart';
import 'package:task_manager_app/data/models/task_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class CompletedTaskListProvider extends ChangeNotifier {
  bool _getCompletedTaskListInProgress = false;
  List<TaskModel> _completedTaskList = [];
  String _errorMessage = '';

  bool get getCompletedTaskListInProgress => _getCompletedTaskListInProgress;
  List<TaskModel> get completedTaskList => _completedTaskList;
  String get errorMessage => _errorMessage;
  void _setLoading(bool isLoading) {
    _getCompletedTaskListInProgress = isLoading;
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
  Future<void> getCompletedTaskList() async {
    _setLoading(true);
    _clearError();

    try {
      final NetworkResponse response = await NetworkCaller.getRequest(
        Urls.completedTasksUrl,
      );

      if (response.isSuccess) {
        List<TaskModel> list = [];
        for (Map<String, dynamic> jsonData in response.body['data']) {
          list.add(TaskModel.fromJson(jsonData));
        }
        _completedTaskList = list;
      } else {
        _setError(response.errorMessage);
      }
    } catch (e) {
      _setError('Failed to load completed tasks. Please try again.');
    } finally {
      _setLoading(false);
    }
  }
  Future<void> refreshTaskList() async {
    await getCompletedTaskList();
  }
  void clearTaskList() {
    _completedTaskList = [];
    notifyListeners();
  }
  void reset() {
    _getCompletedTaskListInProgress = false;
    _completedTaskList = [];
    _errorMessage = '';
    notifyListeners();
  }
}