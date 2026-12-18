import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sales_pilot_pro/core/auth/app_roles.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';

const Color _blue = AppColors.navActive;
const Color _borderColor = AppColors.line;

bool isTaskCreator(Map<String, dynamic> task, Object? currentUserId) {
  if (currentUserId == null) return false;
  final raw = task['created_by'] ?? '';
  final creatorId = raw is Map ? (raw['id'] ?? raw['user_id']) : raw;
  if (creatorId == null) return false;
  return creatorId.toString() == currentUserId.toString();
}

// check is this task assigned to the logged-in user
bool isTaskAssignee(Map<String, dynamic> task, Object? currentUserId) {
  final assignments = task['assignments'];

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
    //print("updated state is this ${widget.task}");
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isHod = auth.role == AppRole.hod;
     final isCreator = isTaskCreator(widget.task, auth.user?.id);
     print("iscreateor $isCreator");
   

    final title =
        (widget.task['title'] ?? widget.task['name'] ?? 'Untitled task')
            .toString();
    final due = _formatDate(widget.task['due_date'] ?? widget.task['dueDate']);
    final priority = (widget.task['priority'] ?? 'medium').toString();
    String disposition = '';
    final list = widget.task['assignments'];
    if (isCreator && list is List && list.isNotEmpty) {
      disposition = (list[0]['disposition_name'] ?? '').toString().trim();
    }
    

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            12,
            disposition.isEmpty ? 12 : 6,
            12,
            12,
          ),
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
                    mainAxisAlignment: MainAxisAlignment.start,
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
                    mainAxisAlignment:
                        MainAxisAlignment.start, 
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: disposition.isEmpty ? 0 : 36, 
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: PriorityPill(priority),
                        ),
                      ),
                      const SizedBox(height: 10), 

                      if (widget.onAssign != null && !isHod)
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
                            borderRadius: BorderRadius.circular(
                              AppRadius.sm + 1,
                            ),
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: _borderColor),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm + 1,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.published_with_changes_rounded,
                                    size: 18,
                                    color: _blue,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Status',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _blue,
                                      fontFamily: AppFonts.display,
                                    ),
                                  ),
                                ],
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
        ),
        if (disposition.isNotEmpty)
          Positioned(
            top: 1.3,
            right: 1.3,
            child: DispositionTag(disposition, radius: 18 - 1.3),
          ),
      ],
    );
  }
}

/// Card for one sub task: title + priority, creator, assignees, due date.
class SubTaskCard extends StatefulWidget {
  final Map<String, dynamic> task;
  final VoidCallback? onEdit;
  final VoidCallback? onUpdateStatus;
  final int childCount;
  final bool expanded;
  final VoidCallback? onToggle;

  const SubTaskCard({
    super.key,
    required this.task,
    this.onEdit,
    this.onUpdateStatus,
    this.childCount = 0,
    this.expanded = false,
    this.onToggle,
  });

  @override
  State<SubTaskCard> createState() => _SubTaskCardState();
}

class _SubTaskCardState extends State<SubTaskCard> {
  @override
  Widget build(BuildContext context) {
    String disposition = '';
    final title = (widget.task['title'] ?? widget.task['name'] ?? 'Untitled')
        .toString();
    final priority = (widget.task['priority'] ?? 'medium').toString();
    final due = _formatDate(widget.task['due_date'] ?? widget.task['dueDate']);
    final assignees = _assigneeText();
    final reason = (widget.task['change_reason'] ?? '').toString();
    final byName = (widget.task['created_by_name'] ?? '').toString();
    final byRole = (widget.task['created_by_role'] ?? '').toString();

    final list = widget.task['assignments'];
    if (list is List && list.isNotEmpty) {
      disposition = (list[0]['disposition_name'] ?? '').toString().trim();
      print("disposition name $disposition");
    }
    final hasTag = disposition.isNotEmpty;

    return Stack(
      children: [
        _CardShell(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title + priority (no tag space needed, buttons are below the tag)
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
                            byRole.isEmpty
                                ? 'By $byName'
                                : 'By $byName ($byRole)',
                            style: _mutedSmallStyle,
                          ),
                          const SizedBox(height: 2),
                        ],
                        _AssigneeLine(
                          assignees: assignees,
                          due: due,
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

                  // Action buttons: pushed below the corner tag
                  if (widget.onEdit != null || widget.onUpdateStatus != null)
                    Padding(
                      padding: EdgeInsets.only(left: 8, top: hasTag ? 22 : 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.onEdit != null)
                            InkWell(
                              onTap: widget.onEdit,
                              borderRadius: BorderRadius.circular(
                                AppRadius.sm + 1,
                              ),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: _blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm + 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: _blue,
                                ),
                              ),
                            ),
                          if (widget.onEdit != null &&
                              widget.onUpdateStatus != null)
                            const SizedBox(width: 6),
                          if (widget.onUpdateStatus != null)
                            InkWell(
                              onTap: widget.onUpdateStatus,
                              borderRadius: BorderRadius.circular(
                                AppRadius.sm + 1,
                              ),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  border: Border.all(color: _borderColor),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm + 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.change_circle_rounded,
                                  size: 18,
                                  color: _blue,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              if (widget.childCount > 0) _viewMoreButton(),
            ],
          ),
        ),

        // Corner tag, inset by the 1px card border so it follows the rounded corner
        if (hasTag)
          Positioned(
            top: 1,
            right: 1,
            child: DispositionTag(disposition, radius: AppRadius.md - 1),
          ),
      ],
    );
  }

  // View More or Less Button
  Widget _viewMoreButton() => Column(
    children: [
      const SizedBox(height: 6),
      const Divider(height: 1, color: _borderColor),
      InkWell(
        onTap: widget.onToggle,
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.expanded
                    ? 'View less'
                    : 'View more (${widget.childCount})',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _blue,
                  fontFamily: AppFonts.display,
                ),
              ),
              Icon(
                widget.expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: _blue,
              ),
            ],
          ),
        ),
      ),
    ],
  );

  String _assigneeText() {
    final assignments = widget.task['assignments'];
    if (assignments is List && assignments.isNotEmpty) {
      // final names = assignments
      //     .whereType<Map>()
      //     .map((a) {
      //       final name = (a['assigned_to_name'] ?? '').toString();
      //       final role = (a['assigned_to_role'] ?? '').toString(); // Name with role show
      //       if (name.isEmpty) return '';
      //       return role.isEmpty ? name : '$name ($role)';
      //     })
      //     .where((n) => n.isNotEmpty)
      //     .toList();
      // if (names.isNotEmpty) return names.join(', ');

      final names = assignments
          .whereType<Map>()
          .map(
            (a) => (a['assigned_to_name'] ?? '').toString(),
          ) // Only Name show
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

// For Assigned to -
class _AssigneeLine extends StatelessWidget {
  const _AssigneeLine({
    required this.assignees,
    required this.due,
    required this.style,
  });

  final String assignees;
  final String due;
  final TextStyle style;

  @override
  @override
  Widget build(BuildContext context) {
    final names = assignees
        .split(',')
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    final hidden = names.length - 2;
    final initials = names.take(2).map((n) => n[0].toUpperCase()).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (names.isNotEmpty) ...[
          const Text(
            'Assigned to',
            style: TextStyle(fontSize: 11, color: AppColors.steel),
          ),
          InkWell(
            // no tap for 1 or 2 names
            onTap: hidden > 0 ? () => _showAll(context, names) : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  _avatars(initials),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: names.take(2).join(', '),
                        children: [
                          if (hidden > 0)
                            TextSpan(
                              text: '  +$hidden more',
                              style: const TextStyle(
                                color: AppColors.regionBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        Text('Due $due', style: style),
      ],
    );
  }

  // small overlapping circles
  Widget _avatars(List<String> initials) => SizedBox(
    width: 24.0 + (initials.length - 1) * 17.0,
    height: 24,
    child: Stack(
      children: [
        for (var i = 0; i < initials.length; i++)
          Positioned(
            left: i * 17.0,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.white,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: AppColors.aiBlueBg,
                child: Text(
                  initials[i],
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.regionBlue,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  // list of all names
  void _showAll(BuildContext context, List<String> names) {
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20), // new
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Assigned to (${names.length})',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        children: [
          SizedBox(
            width: double.maxFinite, // new: use full width
            child: Column(
              children: [
                for (final name in names)
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.aiBlue),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(name[0].toUpperCase())),
                      title: Text(name, style: const TextStyle(fontSize: 14)),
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

class DispositionTag extends StatelessWidget {
  final String name;
  final double radius;
  const DispositionTag(this.name, {super.key, this.radius = AppRadius.md});
  @override
  Widget build(BuildContext context) {
    final color = switch (name.trim().toLowerCase()) {
      'completed' => AppColors.green,
      'follow up' => AppColors.regionOrange,
      'cancel' => AppColors.red,
      'in progress' => AppColors.regionBlue,
      _ => AppColors.steel,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 3, 10, 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(radius),
          bottomLeft: Radius.circular(10),
        ),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: AppColors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          fontFamily: AppFonts.display,
        ),
      ),
    );
  }
}
