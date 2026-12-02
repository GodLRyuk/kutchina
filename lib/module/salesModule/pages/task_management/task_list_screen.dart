import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';
import 'package:kutchina/core/auth/app_roles.dart';
import 'package:kutchina/core/constants/app_theme.dart';
import 'package:kutchina/core/provider/auth_provider.dart';
import 'package:kutchina/core/services/api_services.dart';
import 'package:kutchina/core/widgets/app_background.dart';
import 'package:kutchina/core/widgets/app_bar.dart';
import 'package:kutchina/core/widgets/app_bottom_nav.dart';
import 'package:kutchina/core/widgets/skeleton_loader.dart';
import 'package:kutchina/module/salesModule/pages/task_management/create_task.dart';
import 'package:provider/provider.dart';

class TaskListScreen extends StatefulWidget {
  final bool showBottomNav;

  const TaskListScreen({super.key, this.showBottomNav = true});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // For sales executive
  bool get _isSalesExecutive =>
      context.read<AuthProvider>().role == AppRole.salesExec;
  bool get _canCreateTask => !_isSalesExecutive;
  // Logged-in user's id. Match this to the getter in your AuthProvider.
  String get _myId => context.read<AuthProvider>().user?.id.toString() ?? '';
  // done

  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;
  String? _error;
  String? role;
  String? asm;
  String? bm;
  String? sh;
  String? se;
  String? hod;

  @override
  void initState() {
    super.initState();

    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      //final auth = context.read<AuthProvider>();
      final response = await ApiService.instance.get('/api/v1/task/tree/');

      final resp = response.data;
      //List<dynamic> rows = [];
      if (!mounted) return;

      final mine = <Map<String, dynamic>>[];

      // if (auth.role == AppRole.hod) {
      //   for (final item in resp['data']) {
      //     mine.add(Map<String, dynamic>.from(item as Map));
      //     print("mine is $mine");
      //   }
      // }
      //else {
      for (final item in resp['data']) {
        mine.add(Map<String, dynamic>.from(item as Map));
        //}
      }

      mine.sort((a, b) => '${b['created_at']}'.compareTo('${a['created_at']}'));
      setState(() {
        _tasks = mine;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (e, stackTrace) {
      print("Load Tasks Error: $e");
      print(stackTrace);

      if (!mounted) return;

      setState(() {
        _error = 'Unable to load tasks: $e';
        _loading = false;
      });
    }
  }

  // ******************************************************
  // Map<String, dynamic> _asStringMap(Map row) =>
  //     row.map((key, value) => MapEntry(key.toString(), value));

  /// Walks the whole tree and keeps the user's own tasks.
  // void _collectMyTasks(
  //   List<dynamic> rows,
  //   String myId,
  //   List<Map<String, dynamic>> out,
  // ) {
  //   for (final task in rows.whereType<Map>().map(_asStringMap)) {
  //     if (_isMine(task, myId)) out.add(task);
  //     // Nested lists: assignedToBm, assignedToSH, ...
  //     task.forEach((key, value) {
  //       final k = key.toLowerCase();
  //       if (value is List && (k == 'children' || k.startsWith('assignedto'))) {
  //         _collectMyTasks(value, myId, out);
  //       }
  //     });
  //   }
  // }

  /// True when the user created the task or it is assigned to the user.
  // bool _isMine(Map<String, dynamic> task, String myId) {
  //   if (myId.isEmpty) return false;
  //   if ('${task['created_by']}' == myId) return true;
  //   final assignments = task['assignments'];
  //   return assignments is List &&
  //       assignments.whereType<Map>().any((a) => '${a['assigned_to']}' == myId);
  // }

  // ************************************************************

  Future<void> _openCreateTask({Map<String, dynamic>? task}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(showBottomNav: false, task: task),
      ),
    );

    if (mounted) _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.brand(
        centerImage: const AssetImage('assets/images/logo.jpg'),
        showBackButton: Navigator.of(context).canPop(),
      ),
      body: AppBackground(
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          child: RefreshIndicator(
            onRefresh: _loadTasks,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 19,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.buttonGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Task Management',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: AppFonts.display,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'View and manage assigned work',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // _createButton(),
                // if (_canCreateTask) ...[
                //   const SizedBox(height: 18),
                //   _createButton(),
                // ],
                // const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tasks',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${_tasks.length} total',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const SkeletonLoader(rows: 4)
                // const Padding(
                //   padding: EdgeInsets.symmetric(vertical: 42),
                //   child: Center(child: CircularProgressIndicator()),
                // )
                else if (_error != null)
                  _messageCard(
                    icon: Icons.cloud_off_outlined,
                    message: _error!,
                    action: TextButton(
                      onPressed: _loadTasks,
                      child: const Text('Try again'),
                    ),
                  )
                else if (_tasks.isEmpty)
                  _messageCard(
                    icon: Icons.task_alt_outlined,
                    message: 'No tasks yet. Create a task to get started.',
                  )
                else
                  // ..._tasks.map(_taskCard),
                  ..._tasks.asMap().entries.map(
                    (entry) => _taskCard(
                      entry.value,
                      accent: entry.key.isEven
                          ? AppColors.aiBlue
                          : AppColors.dayEndIconBg,
                    ),
                  ),

                SizedBox(height: MediaQuery.sizeOf(context).height * 0.05),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _canCreateTask
          ? FloatingActionButton.extended(
              onPressed: _openCreateTask,
              backgroundColor: AppColors.regionBlue,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('New task'),
            )
          : null,
      bottomNavigationBar: widget.showBottomNav
          ? const AppBottomNav(backgroundColor: Colors.white)
          : null,
    );
  }

  Widget _messageCard({
    required IconData icon,
    required String message,
    Widget? action,
  }) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Icon(icon, size: 32, color: AppColors.regionBlue),
        const SizedBox(height: 9),
        Text(message, textAlign: TextAlign.center),
        ?action,
      ],
    ),
  );

  // New Card
  Widget _taskCard(Map<String, dynamic> task, {required Color accent}) {
    final title = _string(task['title'], fallback: 'Untitled');
    final priority = _string(task['priority'], fallback: 'low');

     final assignedByMe = '${task['assigned_by']}' == _myId;
    // print("assignedByMe is ${task['assigned_by']}");
    // print("my id is ${_myId}");
    final assignedTask = task['assignments'];
    final assignedTo = assignedTask[0]['assigned_to_name'];
    final assignedBy = assignedTask[0]['assigned_by_name'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: accent, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0B2752),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.regionBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _tag(priority, AppColors.amberLight, AppColors.amberDark),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE9EEF7)),
          const SizedBox(height: 12),

          // Assigned to / Assigned by + View button
          Row(
            children: [
              if (assignedByMe) ...[
                const Text(
                  'Assigned to:',
                  style: TextStyle(fontSize: 11, color: AppColors.steel),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Tooltip(
                        message: assignedTo,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.aiBlueBg,
                          child: Text(
                            assignedTo.isNotEmpty
                                ? assignedTo[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.regionBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          assignedTo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const Text(
                  'Assigned by:',
                  style: TextStyle(fontSize: 11, color: AppColors.steel),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.aiBlueBg,
                        child: Text(
                          assignedBy.isNotEmpty
                              ? assignedBy[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.regionBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          assignedBy,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(width: 8),

              // View button always on right
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _openCreateTask(task: task),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.aiBlueBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.regionBlue.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.regionBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Done

  Widget _tag(String text, Color background, Color foreground) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: foreground,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  String _string(dynamic value, {String fallback = ''}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _formatDate(dynamic value) {
    if (value == null) return '';
    final parsed = DateTime.tryParse(value.toString());
    return parsed == null
        ? value.toString()
        : DateFormat('dd MMM yyyy').format(parsed);
  }
}
