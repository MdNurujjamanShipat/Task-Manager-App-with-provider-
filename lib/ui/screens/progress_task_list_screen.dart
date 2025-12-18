import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/ui/providers/progress_task_list_provider.dart';
import 'package:task_manager_app/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager_app/ui/widgets/snack_bar_message.dart';
import 'package:task_manager_app/ui/widgets/task_card.dart';

class ProgressTaskListScreen extends StatefulWidget {
  const ProgressTaskListScreen({super.key});

  @override
  State<ProgressTaskListScreen> createState() => _ProgressTaskListScreenState();
}

class _ProgressTaskListScreenState extends State<ProgressTaskListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProgressTaskListProvider>(
        context,
        listen: false,
      ).getProgressTaskList();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final progressTaskListProvider = Provider.of<ProgressTaskListProvider>(
      context,
    );
    if (progressTaskListProvider.errorMessage.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showSnackBarMessage(context, progressTaskListProvider.errorMessage);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressTaskListProvider = Provider.of<ProgressTaskListProvider>(
      context,
    );

    return Scaffold(
      body: Visibility(
        visible: !progressTaskListProvider.getProgressTaskListInProgress,
        replacement: CenteredCircularProgress(),
        child: ListView.separated(
          itemCount: progressTaskListProvider.progressTaskList.length,
          itemBuilder: (context, index) {
            return TaskCard(
              taskModel: progressTaskListProvider.progressTaskList[index],
              refreshList: () {
                progressTaskListProvider.refreshTaskList();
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
