
import 'package:flutter/material.dart';
import 'package:task_manager_app/data/models/task_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class CancelledTaskListProvider extends ChangeNotifier {
  bool _getCancelledTaskListInProgress = false;
  List<TaskModel> _cancelledTaskList = [];
  String _errorMessage = '';
  bool get getCancelledTaskListInProgress => _getCancelledTaskListInProgress;
  List<TaskModel> get cancelledTaskList => _cancelledTaskList;
  String get errorMessage => _errorMessage;

  void _setLoading(bool isLoading) {
    _getCancelledTaskListInProgress = isLoading;
    notifyListeners();
  }
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  Future<void> getCancelledTaskList() async {
    _setLoading(true);
    _setError('');

    try {
      final NetworkResponse response = await NetworkCaller.getRequest(
        Urls.cancelledTasksUrl,
      );

      if (response.isSuccess) {
        List<TaskModel> list = [];
        for (Map<String, dynamic> jsonData in response.body['data']) {
          list.add(TaskModel.fromJson(jsonData));
        }
        _cancelledTaskList = list;
      } else {
        _setError(response.errorMessage);
      }
    } catch (e) {
      _setError('Failed to load cancelled tasks. Please try again.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshTaskList() async {
    await getCancelledTaskList();
  }
  void clearTaskList() {
    _cancelledTaskList = [];
    notifyListeners();
  }
  void reset() {
    _getCancelledTaskListInProgress = false;
    _cancelledTaskList = [];
    _errorMessage = '';
    notifyListeners();
  }
}