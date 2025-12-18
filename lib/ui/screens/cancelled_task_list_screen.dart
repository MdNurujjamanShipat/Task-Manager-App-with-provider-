import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/ui/providers/cancelled_task_list_provider.dart';
import 'package:task_manager_app/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager_app/ui/widgets/task_card.dart';

class CancelledTaskListScreen extends StatefulWidget {
  const CancelledTaskListScreen({super.key});

  @override
  State<CancelledTaskListScreen> createState() =>
      _CancelledTaskListScreenState();
}

class _CancelledTaskListScreenState extends State<CancelledTaskListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CancelledTaskListProvider>(
        context,
        listen: false,
      ).getCancelledTaskList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cancelledTaskListProvider = Provider.of<CancelledTaskListProvider>(
      context,
    );
    return Scaffold(
      body: Visibility(
        visible: !cancelledTaskListProvider.getCancelledTaskListInProgress,
        replacement: CenteredCircularProgress(),
        child: ListView.separated(
          itemCount: cancelledTaskListProvider.cancelledTaskList.length,
          itemBuilder: (context, index) {
            return TaskCard(
              taskModel: cancelledTaskListProvider.cancelledTaskList[index],
              refreshList: () {
                cancelledTaskListProvider.refreshTaskList();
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
