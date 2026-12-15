import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_bottom_nav.dart';
import 'package:sales_pilot_pro/core/widgets/app_widgets.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/assign_task_form.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/status_update.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/task_card.dart';
import 'package:provider/provider.dart';

class TaskForm extends StatefulWidget {
  final Map<String, dynamic>? task;
  final bool showBottomNav;
  final ValueChanged<Map<String, dynamic>>? onTaskChanged;

  const TaskForm({
    super.key,
    this.task,
    this.showBottomNav = true,
    this.onTaskChanged,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final List<Map<String, dynamic>> _subTasks = [];

  // Form visibility (sub task mode only; "New task" mode always shows it).
  bool _showForm = false;
  Map<String, dynamic>? _editingTask;
  List<TaskUser> _initialAssignees = [];
  bool _openingEdit = false;

  // Latest data of the opened task
  Map<String, dynamic> _freshTask = {};
  Map<String, dynamic> get _currentTask => {...?widget.task, ..._freshTask};

  bool get _isSubTask => widget.task != null && widget.task!.isNotEmpty;

  int? get _parentId {
    if (!_isSubTask) return null;
    final t = widget.task!;

    debugPrint("task value is ${t['id']}");
    return int.tryParse((t['id']).toString());
  }

  @override
  void initState() {
    super.initState();
    if (_isSubTask) _loadSubTasks();
  }

  // ---------------- Data ----------------

  List _childrenOf(Map node) {
    final out = <dynamic>[];
    node.forEach((key, value) {
      final k = key.toString().toLowerCase();
      if (value is List && (k == 'children' || k.startsWith('assignedto'))) {
        out.addAll(value);
      }
    });
    return out;
  }

  /// Finds a task by id anywhere in the nested tree.
  Map<String, dynamic>? _findNode(List rows, int id) {
    for (final r in rows.whereType<Map>()) {
      final m = Map<String, dynamic>.from(r);
      if (int.tryParse('${m['id']}') == id) return m;
      final hit = _findNode(_childrenOf(m), id);
      if (hit != null) return hit;
    }
    return null;
  }

  /// Flattens the tree depth-first, recording '_depth' for indentation.
  void _flatten(List kids, int depth, List<Map<String, dynamic>> out) {
    for (final k in kids.whereType<Map>()) {
      final m = Map<String, dynamic>.from(k)..['_depth'] = depth;
      out.add(m);
      _flatten(_childrenOf(m), depth + 1, out);
    }
  }

  int _depthOf(int index) => (_subTasks[index]['_depth'] ?? 0) as int;

  // ids of opened tasks (empty = all hidden)
  final Set<String> _openIds = {};

  bool _isOpen(int i) => _openIds.contains('${_subTasks[i]['id']}');

  void _toggle(int i) {
    final id = '${_subTasks[i]['id']}';
    setState(() {
      if (!_openIds.remove(id)) _openIds.add(id);
    });
  }

  int _childCount(int i) {
    var count = 0;
    for (var j = i + 1; j < _subTasks.length; j++) {
      if (_depthOf(j) <= _depthOf(i)) break;
      count++;
    }
    return count;
  }

  List<int> _visibleRows() {
    final rows = <int>[];
    int? hiddenDepth;
    for (var i = 0; i < _subTasks.length; i++) {
      final depth = _depthOf(i);
      if (hiddenDepth != null && depth > hiddenDepth) continue;
      rows.add(i);
      hiddenDepth = _isOpen(i) ? null : depth;
    }
    return rows;
  }

  /// Loads the task tree and picks the children of the opened task.
  Future<void> _loadSubTasks() async {
    final id = _parentId;

    if (id == null) return;

    try {
      final response = await ApiService.instance.get('/api/v1/task/tree/');
      final data = response.data;
      final List rows = data is List
          ? data[0]
          : (data is Map ? (data['data']) : const []);

      final node = _findNode(rows, id);

      if (node == null) {
        debugPrint('task $id not found in tree');
        return;
      }
      final flat = <Map<String, dynamic>>[];
      _flatten(_childrenOf(node), 0, flat);

      if (!mounted) return;
      setState(() {
        _freshTask = node;
        _subTasks
          ..clear()
          ..addAll(flat);
      });

      widget.onTaskChanged?.call(_currentTask);
    } catch (e) {
      debugPrint('task tree error: $e');
    }
  }

  /// Finds the users already assigned to [task].
  Future<List<TaskUser>> _loadAssignees(Map<String, dynamic> task) async {
    final assignments = task['assignments'];
    if (assignments is! List) return [];

    final found = <String, TaskUser>{};
    for (final a in assignments.whereType<Map>()) {
      final id = '${a['assigned_to'] ?? ''}'.trim();
      if (id.isEmpty || id == 'null') continue;

      found[id] = TaskUser(
        id: id,
        userId: '',
        firstName: '${a['assigned_to_name'] ?? ''}'.trim(),
        middleName: '',
        lastName: '',
        email: '',
        phone: '',
        role: '${a['assigned_to_role'] ?? ''}',
      );
    }
    //  print("found value ${found.values.map((u) => '${u.id}:${u.fullName}:${u.role}').toList()}");
    return found.values.toList();
  }

  // ---------------- Form actions ----------------

  void _openCreateForm() {
    setState(() {
      _editingTask = null;
      _initialAssignees = [];
      _showForm = true;
    });
  }

  /// Opens the form filled with the task data in Edit Mode.
  Future<void> _openEditForm(Map<String, dynamic> task) async {
    if (_openingEdit) return;
    _openingEdit = true;
    final assignees = await _loadAssignees(task);
    _openingEdit = false;
    if (!mounted || _showForm) return;

    setState(() {
      _editingTask = task;
      _initialAssignees = assignees;
      _showForm = true;
    });
  }

  void _closeForm() {
    setState(() {
      _editingTask = null;
      _initialAssignees = [];
      _showForm = false;
    });
  }

  void _onCancel() {
    if (_isSubTask) {
      _closeForm();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _onSaved(dynamic data) async {
    // Plain "New task" mode: go back with the result.
    if (!_isSubTask) {
      AppWidgets.toast(context, 'Task created successfully');
      Navigator.pop(context, data ?? true);
      return;
    }

    // Sub task mode: reload so the card appears in the right place.
    final wasEdit = _editingTask != null;
    _closeForm();
    await _loadSubTasks();
    if (!mounted) return;
    AppWidgets.toast(
      context,
      wasEdit ? 'Task updated successfully' : 'Task created successfully',
    );
  }

  @override
  Widget build(BuildContext context) {
    final formVisible =
        !_isSubTask || _showForm; // decide form will open in which mode
    final myId = context.watch<AuthProvider>().user?.id ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: false,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.brand(
        centerImage: const AssetImage('assets/images/logo.jpg'),
        //showBackButton: true,
        showBackButton: !_showForm,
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
          child: RefreshIndicator(
            color: AppColors.regionBlue,
            onRefresh: _loadSubTasks,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Parent task card
                  if (_isSubTask)
                    ParentTaskCard(
                      task: _currentTask,
                      onAssign: _showForm ? null : _openCreateForm,
                      onEdit: (_showForm || !isTaskCreator(_currentTask, myId))
                          ? null
                          : () => _openEditForm(_currentTask),
                      onUpdateStatus:
                          (!_showForm && isTaskAssignee(_currentTask, myId))
                          ? () => showUpdateStatusDialog(context, _currentTask)
                          : null,
                    ),

                  // 2. Assign / edit task form
                  if (formVisible) ...[
                    if (_isSubTask) const SizedBox(height: 16),
                    AssignTaskForm(
                      editingTask: _editingTask,
                      parentId: _parentId,
                      isSubTask: _isSubTask,
                      initialAssignees: _initialAssignees,
                      onSaved: _onSaved,
                      onCancel: _onCancel,
                    ),
                  ],

                  // 3. Sub task tree
                  if (_isSubTask && _subTasks.isNotEmpty && !_showForm) ...[
                    _subTaskHeader(),
                    // for (var i = 0; i < _subTasks.length; i++)
                    //   _treeRow(
                    //     SubTaskCard(
                    //       task: _subTasks[i],
                    //       onEdit: isTaskCreator(_subTasks[i], myId)
                    //           ? () => _openEditForm(_subTasks[i])
                    //           : null,
                    //       onUpdateStatus: isTaskAssignee(_subTasks[i], myId)
                    //           ? () =>
                    //                 showUpdateStatusDialog(context, _subTasks[i])
                    //           : null,
                    //     ),
                    //     depth: _depthOf(i),
                    //     continues: [
                    //       for (var k = 0; k <= _depthOf(i); k++) _hasNext(i, k),
                    //     ],
                    //   ),

                    for (final i in _visibleRows())
                      _treeRow(
                        SubTaskCard(
                          task: _subTasks[i],
                          childCount: _childCount(i),
                          expanded: _isOpen(i),
                          onToggle: () => _toggle(i),
                          onEdit: isTaskCreator(_subTasks[i], myId)
                              ? () => _openEditForm(_subTasks[i])
                              : null,
                          onUpdateStatus: isTaskAssignee(_subTasks[i], myId)
                              ? () => showUpdateStatusDialog(
                                  context,
                                  _subTasks[i],
                                )
                              : null,
                        ),
                        depth: _depthOf(i),
                        continues: [
                          for (var k = 0; k <= _depthOf(i); k++) _hasNext(i, k),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? const AppBottomNav(backgroundColor: Colors.white)
          : null,
    );
  }

  /// "Subtasks (n)" title row, attached to the parent card by a stub line.
  Widget _subTaskHeader() => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: _trunkX0 + _elbowWidth,
          child: CustomPaint(painter: _StubPainter(x: _trunkX0)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Subtasks ',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppFonts.display,
                          color: Colors.black87,
                        ),
                      ),
                      TextSpan(
                        text: '(${_subTasks.length})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontFamily: AppFonts.display,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'By hierarchy',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.black54,
                    fontFamily: AppFonts.display,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  static const double _trunkX0 = 16;
  static const double _laneStep = 24;
  static const double _elbowWidth = 16;

  bool _hasNext(int i, int level) {
    for (var j = i + 1; j < _subTasks.length; j++) {
      final d = _depthOf(j);
      if (d < level) return false;
      if (d == level) return true;
    }
    return false;
  }

  /// One tree row: guide column (one lane per level) + the card.
  Widget _treeRow(
    Widget card, {
    required int depth,
    required List<bool> continues,
  }) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: _trunkX0 + depth * _laneStep + _elbowWidth,
          child: CustomPaint(
            painter: _TreeLinePainter(
              continues: continues,
              x0: _trunkX0,
              laneStep: _laneStep,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: card,
          ),
        ),
      ],
    ),
  );
}

/// Draws the guides for one row. Lane k belongs to the ancestor at depth k:
/// a full-height trunk when that level has a later sibling. The row's own
/// lane also gets a rounded elbow into the card.
const Color _lineColor = AppColors.regionBlue;

class _TreeLinePainter extends CustomPainter {
  final List<bool> continues; // index = level, last = this row's own level
  final double x0;
  final double laneStep;
  _TreeLinePainter({
    required this.continues,
    required this.x0,
    required this.laneStep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _lineColor
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const y = 22.0; // where the elbow meets the card (title line centre)
    final own = continues.length - 1;

    for (var k = 0; k < continues.length; k++) {
      final x = x0 + k * laneStep;
      final top = k == own ? -12.0 : 0.0;
      final path = Path();
      if (continues[k]) {
        path
          ..moveTo(x, top)
          ..lineTo(x, size.height);
      } else if (k == own) {
        path
          ..moveTo(x, top)
          ..lineTo(x, y - 8);
      }
      if (k == own) {
        path
          ..moveTo(x, y - 8)
          ..quadraticBezierTo(x, y, x + 8, y)
          ..lineTo(size.width + 1, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_TreeLinePainter old) => true;
}

/// Vertical stub from the parent card down to the first subtask row, so the
/// tree is visibly attached to its parent.
class _StubPainter extends CustomPainter {
  final double x;
  _StubPainter({required this.x});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _lineColor
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
  }

  @override
  bool shouldRepaint(_StubPainter old) => old.x != x;
}
