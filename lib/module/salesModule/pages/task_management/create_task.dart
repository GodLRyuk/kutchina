import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/auth/app_roles.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_bottom_nav.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/status_update.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/task_element.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/task_form.dart';
import 'package:provider/provider.dart';

class CreateTaskScreen extends StatefulWidget {
  final bool showBottomNav;
  final Map<String, dynamic>? task;

  const CreateTaskScreen({super.key, this.showBottomNav = true, this.task});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  late Map<String, dynamic>? _task = widget.task;
  bool get _hasTask => widget.task != null && widget.task!.isNotEmpty;

  Future<void> _openForm(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            // TaskForm(task: widget.task, showBottomNav: widget.showBottomNav),
            TaskForm(
              task: _task,
              showBottomNav: widget.showBottomNav,
              onTaskChanged: (updated) {
                if (mounted) setState(() => _task = updated);
              },
            ),
      ),
    );
    if (result != null && context.mounted) Navigator.pop(context, result);
  }

  @override
  void initState() {
    super.initState();
    //print("Task receive in create task page ${widget.task}");
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasTask) return TaskForm(showBottomNav: widget.showBottomNav);

    final auth = context.watch<AuthProvider>();
    final isSalesExecutive = auth.role == AppRole.salesExec;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: false,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.brand(
        centerImage: const AssetImage('assets/images/logo.jpg'),
        showBackButton: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.regionBlue,
              child: const Icon(Icons.person, color: Colors.white, size: 21),
            ),
          ),
        ],
      ),
      body: AppBackground(
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: TaskElement.taskElementSummaryCard(
              //widget.task!,
              _task!,
              buttonText: isSalesExecutive ? 'Update Status' : 'View Task Flow',
              onReassign: () => isSalesExecutive
                  ? showUpdateStatusDialog(context, _task!)
                  : _openForm(context),
              
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? const AppBottomNav(backgroundColor: Colors.white)
          : null,
    );
  }
}
