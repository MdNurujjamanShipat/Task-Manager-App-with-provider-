
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/ui/providers/new_task_list_provider.dart';
import 'package:task_manager_app/ui/screens/add_new_task_screen.dart';
import 'package:task_manager_app/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager_app/ui/widgets/snack_bar_message.dart';
import 'package:task_manager_app/ui/widgets/task_card.dart';

class NewTaskListScreen extends StatefulWidget {
  const NewTaskListScreen({super.key});

  @override
  State<NewTaskListScreen> createState() => _NewTaskListScreenState();
}

class _NewTaskListScreenState extends State<NewTaskListScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NewTaskListProvider>(context, listen: false)
          .getAllTaskData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newTaskListProvider = Provider.of<NewTaskListProvider>(context);
    if (newTaskListProvider.newTaskError.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showSnackBarMessage(context, newTaskListProvider.newTaskError);
      });
    }

    if (newTaskListProvider.taskCountError.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showSnackBarMessage(context, newTaskListProvider.taskCountError);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final newTaskListProvider = Provider.of<NewTaskListProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          spacing: 8,
          children: [
            const SizedBox(),
            _buildTaskSummaryListView(newTaskListProvider),
            Visibility(
              visible: !newTaskListProvider.getNewTaskListInProgress,
              replacement: SizedBox(
                height: 200,
                child: CenteredCircularProgress(),
              ),
              child: ListView.separated(
                itemCount: newTaskListProvider.newTaskList.length,
                primary: false,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return TaskCard(
                    taskModel: newTaskListProvider.newTaskList[index],
                    refreshList: () {
                      newTaskListProvider.refreshAllData();
                    },
                  );
                },
                separatorBuilder: (context, index) {
                  return SizedBox(height: 8);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onTapAddNewTaskButton,
        child: Icon(Icons.add),
      ),
    );
  }

  void _onTapAddNewTaskButton() {
    Navigator.pushNamed(context, AddNewTaskScreen.name);
  }
  Widget _buildTaskSummaryListView(NewTaskListProvider provider) {
    return SizedBox(
      height: 60,
      child: Visibility(
        visible: !provider.getTaskCountInProgress,
        replacement: CenteredCircularProgress(),
        child: ListView.builder(
          itemCount: provider.taskCountList.length,
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            return Card(
              elevation: 0,
              color: Colors.white,
              margin: EdgeInsets.only(left: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    Text(
                      provider.taskCountList[index].sum.toString(),
                      style: TextTheme.of(context).titleMedium,
                    ),
                    Text(
                      provider.taskCountList[index].id,
                      style: TextTheme.of(context).labelSmall,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
