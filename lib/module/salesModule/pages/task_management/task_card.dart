import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kutchina/core/constants/app_theme.dart';

const Color _blue = AppColors.navActive;
const Color _borderColor = AppColors.line;

bool isTaskCreator(Map<String, dynamic> task, Object? currentUserId) {
  if (currentUserId == null) return false;
  //print("task is this ***************************$task");
  final raw =
      task['created_by'] ?? '';
      // task['created_by_id'] ??
      // task['creator_id'] ??
      // task['createdBy'];
  //print("raw is this ***************************$raw");
  final creatorId = raw is Map ? (raw['id'] ?? raw['user_id']) : raw;
  if (creatorId == null) return false;
  return creatorId.toString() == currentUserId.toString();
}

// check is this task assigned to the logged-in user
bool isTaskAssignee(Map<String, dynamic> task, Object? currentUserId) {
  final assignments = task['assignments'];
  //print("assignments is this ***************************$assignments");
  if (currentUserId == null || assignments is! List) return false;
  return assignments.whereType<Map>().any(
    (a) => '${a['assigned_to']}' == '$currentUserId',
  );
}

class ParentTaskCard extends StatefulWidget {
  final Map<String, dynamic> task;
  final VoidCallback? onAssign;
  final VoidCallback? onEdit;
  final VoidCallback? onUpdateStatus;

  const ParentTaskCard({
    super.key,
    required this.task,
    this.onAssign,
    this.onEdit,
    this.onUpdateStatus,
  });

  @override
  State<ParentTaskCard> createState() => _ParentTaskCardState();
}

class _ParentTaskCardState extends State<ParentTaskCard> {
  void initState() {
    super.initState();
    print("updated state is this ${widget.task}");
   // print("task is this ${widget.task}");
  }

  @override
  Widget build(BuildContext context) {
    final title =
        (widget.task['title'] ?? widget.task['name'] ?? 'Untitled task')
            .toString();
    final due = _formatDate(widget.task['due_date'] ?? widget.task['dueDate']);
    final priority = (widget.task['priority'] ?? 'medium').toString();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.aiBlue.withValues(alpha: 0.55),
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A5B8DEF),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left icon tile
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.aiBlueChipBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.aiBlueBorder),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 32,
                  color: _blue,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(width: 1, color: _borderColor),
            const SizedBox(width: 12),

            // Middle: chip, title, due date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.aiBlueChipBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Parent task',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: _blue,
                        fontFamily: AppFonts.display,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                      fontFamily: AppFonts.display,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        size: 15,
                        color: AppColors.steel,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          due,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                            fontFamily: AppFonts.display,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '•  Due Date',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.steel,
                          fontFamily: AppFonts.display,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Right: priority + buttons
            SizedBox(
              width: 112,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: PriorityPill(priority),
                  ),
                  const SizedBox(height: 8),

                  if (widget.onAssign != null)
                    _CardButton(
                      label: 'Assign task',
                      icon: Icons.groups_2_outlined,
                      onTap: widget.onAssign!,
                    ),
                  if (widget.onAssign != null && widget.onEdit != null)
                    const SizedBox(height: 8),

                  if (widget.onEdit != null)
                    _CardButton(
                      label: 'Edit task',
                      icon: Icons.edit_outlined,
                      outlined: true,
                      onTap: widget.onEdit!,
                    ),


                  // For update status
                  if (widget.onUpdateStatus != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        onTap: widget.onUpdateStatus,
                        borderRadius: BorderRadius.circular(AppRadius.sm + 1),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            border: Border.all(color: _borderColor),
                            borderRadius: BorderRadius.circular(
                              AppRadius.sm + 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.update_rounded,
                            size: 18,
                            color: _blue,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card for one sub task: title + priority, creator, assignees, due date.
class SubTaskCard extends StatefulWidget {
  final Map<String, dynamic> task;
  final VoidCallback? onEdit;
  final VoidCallback? onUpdateStatus;

  const SubTaskCard({
    super.key,
    required this.task,
    this.onEdit,
    this.onUpdateStatus,
  });

  @override
  State<SubTaskCard> createState() => _SubTaskCardState();
}

class _SubTaskCardState extends State<SubTaskCard> {
  @override
  Widget build(BuildContext context) {
    final title = (widget.task['title'] ?? widget.task['name'] ?? 'Untitled')
        .toString();
    final priority = (widget.task['priority'] ?? 'medium').toString();
    final due = _formatDate(widget.task['due_date'] ?? widget.task['dueDate']);
    final assignees = _assigneeText();
    final reason = (widget.task['change_reason'] ?? '').toString();
    final byName = (widget.task['created_by_name'] ?? '').toString();
    final byRole = (widget.task['created_by_role'] ?? '').toString();

    return _CardShell(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.charcoal,
                          fontFamily: AppFonts.display,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PriorityPill(priority),
                  ],
                ),
                const SizedBox(height: 4),
                if (byName.isNotEmpty) ...[
                  Text(
                    byRole.isEmpty ? 'By $byName' : 'By $byName ($byRole)',
                    style: _mutedSmallStyle,
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  [
                    if (assignees.isNotEmpty) 'Assigned to $assignees',
                    'Due $due',
                  ].join(' · '),
                  style: _bodyStyle,
                ),
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Reason: $reason',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _mutedSmallStyle,
                  ),
                ],
              ],
            ),
          ),
          if (widget.onEdit != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onEdit,
              borderRadius: BorderRadius.circular(AppRadius.sm + 1),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _blue.withOpacity(0.1),
                  //border: Border.all(color: _borderColor),
                  borderRadius: BorderRadius.circular(AppRadius.sm + 1),
                ),
                child: const Icon(Icons.edit_outlined, size: 18, color: _blue),
              ),
            ),
          ],

          // For update status
          
          if (widget.onUpdateStatus != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: widget.onUpdateStatus,
              borderRadius: BorderRadius.circular(AppRadius.sm + 1),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  border: Border.all(color: _borderColor),
                  borderRadius: BorderRadius.circular(AppRadius.sm + 1),
                ),
                child: const Icon(Icons.change_circle_rounded, size: 18, color: _blue),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _assigneeText() {
    final assignments = widget.task['assignments'];
    if (assignments is List && assignments.isNotEmpty) {
      final names = assignments
          .whereType<Map>()
          .map((a) {
            final name = (a['assigned_to_name'] ?? '').toString();
            final role = (a['assigned_to_role'] ?? '').toString();
            if (name.isEmpty) return '';
            return role.isEmpty ? name : '$name ($role)';
          })
          .where((n) => n.isNotEmpty)
          .toList();
      if (names.isNotEmpty) return names.join(', ');
    }

    final list = widget.task['assignees'];
    if (list is List && list.isNotEmpty) {
      return list
          .map(
            (a) => a is Map
                ? (a['name'] ?? a['full_name'] ?? a['username'] ?? '')
                      .toString()
                : a.toString(),
          )
          .where((n) => n.isNotEmpty)
          .join(', ');
    }
    return '';
  }
}

/// Priority badge: high = red, medium = amber, low = grey.
class PriorityPill extends StatelessWidget {
  final String priority;

  const PriorityPill(this.priority, {super.key});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (priority.toLowerCase()) {
      'high' => (AppColors.redLight, AppColors.red),
      'low' => (AppColors.coldBg, AppColors.coldText),
      _ => (AppColors.amberLight, AppColors.amberDark),
    };
    final label = priority.isEmpty
        ? priority
        : priority[0].toUpperCase() + priority.substring(1).toLowerCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fg,
          fontFamily: AppFonts.display,
        ),
      ),
    );
  }
}

/// White rounded box with border and shadow, used by the sub task card.
class _CardShell extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;

  const _CardShell({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: _borderColor),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

/// Compact button on the right of the parent card.

class _CardButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool outlined;
  final VoidCallback onTap;

  const _CardButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.buttonGradientStart;
    final fg = outlined ? accent : AppColors.white;
    final radius = BorderRadius.circular(11);

    return Material(
      color: outlined ? AppColors.white : accent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: outlined
              ? BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: accent, width: 1.2),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontFamily: AppFonts.display,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const TextStyle _mutedSmallStyle = TextStyle(
  fontSize: 12.5,
  color: AppColors.steel,
  fontFamily: AppFonts.display,
);

const TextStyle _bodyStyle = TextStyle(
  fontSize: 13,
  color: AppColors.ink,
  fontFamily: AppFonts.display,
);

String _formatDate(Object? raw) {
  final date = DateTime.tryParse(raw?.toString() ?? '');
  return date == null ? '-' : DateFormat('dd MMM yyyy').format(date);
}
