import 'package:flutter/material.dart';
import 'package:task_manager_app/data/models/task_count_model.dart';
import 'package:task_manager_app/data/models/task_model.dart';
import 'package:task_manager_app/data/service/network_caller.dart';
import 'package:task_manager_app/data/utils/urls.dart';

class NewTaskListProvider extends ChangeNotifier {
  bool _getNewTaskListInProgress = false;
  List<TaskModel> _newTaskList = [];
  String _newTaskError = '';

  bool _getTaskCountInProgress = false;
  List<TaskCountModel> _taskCountList = [];
  String _taskCountError = '';
  bool get getNewTaskListInProgress => _getNewTaskListInProgress;
  List<TaskModel> get newTaskList => _newTaskList;
  String get newTaskError => _newTaskError;

  bool get getTaskCountInProgress => _getTaskCountInProgress;
  List<TaskCountModel> get taskCountList => _taskCountList;
  String get taskCountError => _taskCountError;
  Future<void> getAllTaskData() async {
    await Future.wait([getNewTaskList(), getTaskCountList()]);
  }

  Future<void> refreshAllData() async {
    await getAllTaskData();
  }

  Future<void> getNewTaskList() async {
    _getNewTaskListInProgress = true;
    _newTaskError = '';
    notifyListeners();

    try {
      final NetworkResponse response = await NetworkCaller.getRequest(
        Urls.newTasksUrl,
      );

      if (response.isSuccess) {
        List<TaskModel> list = [];
        for (Map<String, dynamic> jsonData in response.body['data']) {
          list.add(TaskModel.fromJson(jsonData));
        }
        _newTaskList = list;
      } else {
        _newTaskError = response.errorMessage;
      }
    } catch (e) {
      _newTaskError = 'Failed to load new tasks. Please try again.';
    } finally {
      _getNewTaskListInProgress = false;
      notifyListeners();
    }
  }

  Future<void> getTaskCountList() async {
    _getTaskCountInProgress = true;
    _taskCountError = '';
    notifyListeners();

    try {
      final NetworkResponse response = await NetworkCaller.getRequest(
        Urls.taskCountUrl,
      );

      if (response.isSuccess) {
        List<TaskCountModel> list = [];
        for (Map<String, dynamic> jsonData in response.body['data']) {
          list.add(TaskCountModel.fromJson(jsonData));
        }
        _taskCountList = list;
      } else {
        _taskCountError = response.errorMessage;
      }
    } catch (e) {
      _taskCountError = 'Failed to load task count. Please try again.';
    } finally {
      _getTaskCountInProgress = false;
      notifyListeners();
    }
  }

  void clearAllData() {
    _newTaskList = [];
    _taskCountList = [];
    _newTaskError = '';
    _taskCountError = '';
    notifyListeners();
  }

  void reset() {
    _getNewTaskListInProgress = false;
    _getTaskCountInProgress = false;
    _newTaskList = [];
    _taskCountList = [];
    _newTaskError = '';
    _taskCountError = '';
    notifyListeners();
  }
}
