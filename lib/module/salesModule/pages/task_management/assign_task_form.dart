import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/widgets/app_widgets.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/task_management/task_element.dart';
import 'package:provider/provider.dart';

class AssignTaskForm extends StatefulWidget {
  final Map<String, dynamic>? editingTask;
  final int? parentId;
  final bool isSubTask;

  final List<TaskUser> initialAssignees;

  final ValueChanged<dynamic> onSaved;

  final VoidCallback onCancel;

  const AssignTaskForm({
    super.key,
    this.editingTask,
    this.parentId,
    this.isSubTask = false,
    this.initialAssignees = const [],
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<AssignTaskForm> createState() => _AssignTaskFormState();
}

class _AssignTaskFormState extends State<AssignTaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assigneeController = TextEditingController();
  final _reasonController = TextEditingController();

  late final List<TaskUser> _initialAssignees = List.of(
    widget.initialAssignees,
  );

  DateTime _dueDate = DateTime.now();
  String _priority = 'medium';
  
  bool _submitting = false;

  bool get _isEditMode => widget.editingTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.editingTask;
    if (task == null) return;
    // String jsonString = jsonEncode(task);
    // print("full task: $jsonString");

    // Edit mode: Prefilled with data.
    _titleController.text = (task['title'] ?? task['name'] ?? '').toString();
    _descriptionController.text = (task['description'] ?? '').toString();
    _dueDate =
        DateTime.tryParse('${task['due_date'] ?? task['dueDate']}') ??
        DateTime.now();
    _priority = (task['priority'] ?? 'medium').toString().toLowerCase();
    // _status = (task['status'] ?? 'pending').toString().toLowerCase();
    _assigneeController.text = _initialAssignees.map((u) => u.id).join(', ');
   
  }
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assigneeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildPayload() {
    final assigneeIds = _assigneeController.text
        .split(',')
        .map((v) => int.tryParse(v.trim()))
        .whereType<int>()
        .toList();

    return {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'due_date': DateFormat('yyyy-MM-dd').format(_dueDate),
      'priority': _priority,
      'assignee_ids': assigneeIds,
      'change_reason': _isEditMode ? _reasonController.text.trim() : '',
      if (!_isEditMode) 'parent_task_id': widget.parentId,
    };
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    if (_isEditMode && _reasonController.text.trim().isEmpty) {
      AppWidgets.toast(context, 'Please enter a reason for the change');
      return;
    }

    setState(() => _submitting = true);
    try {
      final task = widget.editingTask;
      final response = task != null
          ? await ApiService.instance.patch(
              '/api/v1/task/tasks/${task['id'] ?? task['task_id']}/',
              data: _buildPayload(),
            )
          : await ApiService.instance.post(
              '/api/v1/task/tasks/',
              data: _buildPayload(),
            );
      // _submitting stays true: the parent now closes this form.
      if (mounted) widget.onSaved(response.data);
    } on ApiException catch (error) {
      _showError(error.message);
    } catch (e) {
      debugPrint('task save error: $e');
      _showError(
        _isEditMode
            ? 'Unable to update task'
            : (widget.isSubTask
                  ? 'Unable to create sub task'
                  : 'Unable to create task'),
      );
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _submitting = false);
    AppWidgets.toast(context, message);
  }

  String get _submitLabel {
    if (_submitting) return _isEditMode ? 'Updating…' : 'Creating…';
    if (_isEditMode) return 'Update Task  →';
    return widget.isSubTask ? 'Create Sub Task  →' : 'Create Task  →';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TaskElement.taskElementForm(
            context,
            titleController: _titleController,
            descriptionController: _descriptionController,
            assigneeController: _assigneeController,
            reasonController: _reasonController,
            dueDate: _dueDate,
            onDueDateChanged: (v) => setState(() => _dueDate = v),
            priority: _priority,
            onPriorityChanged: (v) => setState(() => _priority = v),
            userRole: auth.role,
            // A sub task is a new task, so everyone can edit the fields.
            canEditCoreFields: true,
            initialAssignees: _initialAssignees,
            isEditMode: _isEditMode,
             
          ),
          const SizedBox(height: 21),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: _submitLabel,
                    onPressed: _submitting ? null : _submit,
                    gradient: AppColors.buttonGradient,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    label: 'Cancel',
                    onPressed: _submitting ? null : widget.onCancel,
                    color: const Color(0xFF075092),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Large rounded button. Grey when disabled.
class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final LinearGradient? gradient;
  final Color? color;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: onPressed == null ? null : gradient,
        color: onPressed == null ? AppColors.steelLight : color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontFamily: AppFonts.display,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
