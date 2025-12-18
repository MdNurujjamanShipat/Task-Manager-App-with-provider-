import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/ui/providers/completed_task_list_provider.dart';
import 'package:task_manager_app/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager_app/ui/widgets/snack_bar_message.dart';
import 'package:task_manager_app/ui/widgets/task_card.dart';

class CompletedTaskListScreen extends StatefulWidget {
  const CompletedTaskListScreen({super.key});

  @override
  State<CompletedTaskListScreen> createState() =>
      _CompletedTaskListScreenState();
}

class _CompletedTaskListScreenState extends State<CompletedTaskListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CompletedTaskListProvider>(
        context,
        listen: false,
      ).getCompletedTaskList();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final completedTaskListProvider = Provider.of<CompletedTaskListProvider>(
      context,
    );
    if (completedTaskListProvider.errorMessage.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showSnackBarMessage(context, completedTaskListProvider.errorMessage);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedTaskListProvider = Provider.of<CompletedTaskListProvider>(
      context,
    );

    return Scaffold(
      body: Visibility(
        visible: !completedTaskListProvider.getCompletedTaskListInProgress,
        replacement: CenteredCircularProgress(),
        child: ListView.separated(
          itemCount: completedTaskListProvider.completedTaskList.length,
          itemBuilder: (context, index) {
            return TaskCard(
              taskModel: completedTaskListProvider.completedTaskList[index],
              refreshList: () {
                completedTaskListProvider.refreshTaskList();
              },
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(height: 8);
          },
        ),
      ),
    );
  }
}
