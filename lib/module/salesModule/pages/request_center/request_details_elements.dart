import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/module/salesModule/models/request_model.dart';

class RequestElements {
  static Widget leaveView({
    required RequestModel request,
    required String? decision,
    required TextEditingController remarksCtrl,
    required VoidCallback onReject,
    required VoidCallback onRemarksChanged,
    required VoidCallback onSubmit,
    required bool isSalesExecutive,
    required VoidCallback onApprove,
  }) {
    // Demo leave data (replace with real fields from the model later)
    const leaveType = 'Casual Leave';
    const fromDate = '12 Dec 2026';
    const toDate = '14 Dec 2026';
    const days = 3;
    const reason = 'Family function';
    const appliedOn = '08 Dec 2026';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _requestHeader(
          label: 'LEAVE APPROVAL',
          icon: Icons.beach_access_rounded,
          title: 'Leave Requested',
          value: '₹$days',
          unit: 'Days',
        ),
        const SizedBox(height: 14),
        _employeeCard(request.raisedBy),
        const SizedBox(height: 14),
        sectionCard(
          title: 'Leave details',
          icon: Icons.beach_access_rounded,
          borderColor: AppColors.aiBlue,
          children: [
            detailLine(Icons.category_outlined, 'Leave type', leaveType),
            detailDivider(),
            detailLine(Icons.event_available_rounded, 'From', fromDate),
            detailDivider(),
            detailLine(Icons.event_busy_rounded, 'To', toDate),
            detailDivider(),
            detailLine(Icons.today_rounded, 'Days', '$days'),
            detailDivider(),
            detailLine(Icons.notes_rounded, 'Reason', reason),
            detailDivider(),
            detailLine(Icons.schedule_rounded, 'Applied on', appliedOn),
          ],
        ),
        const SizedBox(height: 14),
        if (!isSalesExecutive) ...[
          decisionPanel(
            decision: decision,
            remarksCtrl: remarksCtrl,
            onEscalate: () {},
            onReject: onReject,
            onRemarksChanged: onRemarksChanged,
            onSubmit: onSubmit,
            onApprove: onApprove,
            showApprove: true,
            showEscalate: false,
            showReject: true,
          ),
        ],
      ],
    );
  }

  static Widget _requestHeader({
    required String label,
    required IconData icon,
    required String title,
    required String value,
    String? unit,
    List<Color>? colors,
  }) {
    TextStyle t(double size, FontWeight w) => TextStyle(
      fontFamily: AppFonts.body,
      fontSize: size,
      fontWeight: w,
      color: AppColors.white,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors ?? [const Color(0xFF0A2E7A), AppColors.aiBlue],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, size: 14, color: AppColors.white),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: t(
                        11,
                        FontWeight.w700,
                      ).copyWith(letterSpacing: 0.8),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _statusChip("Pending"),
            ],
          ),
          const SizedBox(height: 22),
          Text(title, style: t(12, FontWeight.w400)),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: t(40, FontWeight.w800).copyWith(height: 1.1),
                  ),
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(unit, style: t(16, FontWeight.w600)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  static Widget _statusChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFFE65100),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE65100),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _employeeCard(String raisedBy) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.steel.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.aiBlue,
              shape: BoxShape.circle,
            ),
            child: Text(
              _initials(raisedBy),
              style: const TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Raised by',
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 12,
                    color: AppColors.steel,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  raisedBy,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.aiBlue.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Team member',
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.aiBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name
        .replaceAll(RegExp(r'\(.*?\)'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  // ───────────────────────── CREDIT / EXPENSE ─────────────────────────
  // Build these the same way as leaveView when you are ready.
  static Widget creditView({
    required RequestModel request,
    required String? decision,
    required TextEditingController remarksCtrl,
    required VoidCallback onEscalate,
    required VoidCallback onReject,
    required VoidCallback onRemarksChanged,
    required VoidCallback onSubmit,
    required bool isSalesExecutive,
    required bool isHod,
    required VoidCallback onApprove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _requestHeader(
          label: 'CREDIT APPROVAL',
          icon: Icons.trending_up_rounded,
          title: 'Credit Limit Requested',
          value: '₹${request.requestedAmount ?? 0}',
          colors: const [Color(0xFF1C4455), Color(0xFF2DB8C5)],
        ),
        const SizedBox(height: 14),
        sectionCard(
          title: 'Credit Limit Increase',
          icon: Icons.trending_up_rounded,
          borderColor: AppColors.aiBlue,
          children: [
            detailLine(Icons.title_rounded, 'Title', request.title),
            detailDivider(),
            detailLine(
              Icons.person_outline_rounded,
              'Raised By',
              request.raisedBy,
            ),
            detailDivider(),
            detailLine(
              Icons.account_balance_wallet_outlined,
              'Current Limit',
              '₹${request.amount ?? 0}',
            ),
            detailDivider(),
            detailLine(
              Icons.add_card_rounded,
              'Requested Limit',
              '₹${request.requestedAmount ?? 0}',
            ),
          ],
        ),
        if (!isSalesExecutive) ...[
          const SizedBox(height: 14),
          decisionPanel(
            decision: decision,
            remarksCtrl: remarksCtrl,
            onApprove: onApprove,
            onEscalate: onEscalate,
            onReject: onReject,
            onRemarksChanged: onRemarksChanged,
            onSubmit: onSubmit,
            showApprove: isHod, // HOD: Approve + Reject
            showEscalate: !isHod, // ASM, BM, SH: Escalate + Reject
            showReject: true,
          ),
        ],
      ],
    );
  }

  //*************************** EXPENSE VIEW ************************* */

  static Widget expenseView({
    required RequestModel request,
    required String? decision,
    required TextEditingController remarksCtrl,
    required VoidCallback onEscalate,
    required VoidCallback onReject,
    required VoidCallback onRemarksChanged,
    required VoidCallback onSubmit,
    required bool isSalesExecutive,
    required bool isHod,
    required VoidCallback onApprove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _requestHeader(
          label: 'EXPENSE APPROVAL',
          icon: Icons.receipt_long_rounded,
          title: 'Expense Claimed',
          value: '₹${request.amount ?? 0}',
          colors: const [Color(0xFF9A3412), Color(0xFFF59E42)], // orange
        ),
        const SizedBox(height: 14),
        sectionCard(
          title: 'Expense Claim',
          icon: Icons.receipt_long_rounded,
          borderColor: AppColors.aiBlue,
          children: [
            detailLine(Icons.title_rounded, 'Title', request.title),
            detailDivider(),
            detailLine(
              Icons.subtitles_outlined,
              'Description',
              request.subTitle,
            ),
            detailDivider(),
            detailLine(
              Icons.person_outline_rounded,
              'Raised By',
              request.raisedBy,
            ),
            detailDivider(),
            detailLine(
              Icons.currency_rupee_rounded,
              'Amount',
              '₹${request.amount ?? 0}',
            ),
          ],
        ),
        if (!isSalesExecutive) ...[
          const SizedBox(height: 14),
          decisionPanel(
            decision: decision,
            remarksCtrl: remarksCtrl,
            onApprove: onApprove,
            onEscalate: onEscalate,
            onReject: onReject,
            onRemarksChanged: onRemarksChanged,
            onSubmit: onSubmit,
            showApprove: isHod, // HOD: Approve + Reject
            showEscalate: !isHod, // ASM, BM, SH: Escalate + Reject
            showReject: true,
          ),
        ],
      ],
    );
  }

  // ───────────────────────── SHARED: DECISION PANEL ─────────────────────────
  // Remarks + Escalate/Reject + Submit. Reuse in every request type.

  static Widget decisionPanel({
    required String? decision,
    required TextEditingController remarksCtrl,
    required VoidCallback onEscalate,
    required VoidCallback onReject,
    required VoidCallback onRemarksChanged,
    required VoidCallback onSubmit,
    required VoidCallback onApprove,
    required bool showApprove,
    required bool showEscalate,
    required bool showReject,
  }) {
    final needsRemarks = decision == 'reject';
    OutlineInputBorder border(Color c, {double w = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionCard(
          title: 'Your decision',
          icon: Icons.fact_check_outlined,
          borderColor: AppColors.steel,
          children: [
            const SizedBox(height: 6),
            TextField(
              controller: remarksCtrl,
              minLines: 3,
              maxLines: 3,
              onChanged: (_) => onRemarksChanged(),
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 13,
                color: AppColors.ink,
              ),
              decoration: InputDecoration(
                labelText: needsRemarks
                    ? 'Remarks (required)'
                    : 'Remarks (optional)',
                labelStyle: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 13,
                  color: needsRemarks ? AppColors.red : AppColors.steel,
                ),
                hintText: 'Add a note for the employee',
                hintStyle: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 13,
                  color: AppColors.steel.withValues(alpha: 0.7),
                ),
                alignLabelWithHint: true,
                filled: true,
                fillColor: AppColors.steel.withValues(alpha: 0.05),
                contentPadding: const EdgeInsets.all(14),
                border: border(AppColors.steel.withValues(alpha: 0.3)),
                enabledBorder: border(
                  needsRemarks && remarksCtrl.text.trim().isEmpty
                      ? AppColors.red.withValues(alpha: 0.6)
                      : AppColors.steel.withValues(alpha: 0.3),
                ),
                focusedBorder: border(AppColors.aiBlue, w: 1.5),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Approve
                if (showApprove) ...[
                  Expanded(
                    child: _decisionTile(
                      'Approve',
                      Icons.check_circle_outline_rounded,
                      AppColors.green,
                      onApprove,
                      decision == 'approve',
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                // Escalate
                if (showEscalate) ...[
                  Expanded(
                    child: _decisionTile(
                      'Escalate',
                      Icons.trending_up_rounded,
                      AppColors.aiBlue,
                      onEscalate,
                      decision == 'escalate',
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                // Reject
                Expanded(
                  child: _decisionTile(
                    'Reject',
                    Icons.cancel_outlined,
                    AppColors.red,
                    onReject,
                    decision == 'reject',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        filledButton(
          'Submit decision',
          Icons.send_rounded,
          AppColors.aiBlue,
          onSubmit,
        ),
      ],
    );
  }

  static Widget _decisionTile(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool selected,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 64,
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: selected ? 2 : 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? Icons.check_circle_rounded : icon,
              size: 20,
              color: selected ? Colors.white : color,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── SHARED: SMALL WIDGETS ─────────────────────────

  static Widget filledButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(60),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: 1.5),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }

  /// White card with a coloured border and a coloured title strip.
  static Widget sectionCard({
    required String title,
    required IconData icon,
    required Color borderColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: borderColor.withValues(alpha: 0.10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: borderColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }

  static Widget detailDivider() => Divider(
    height: 1,
    thickness: 1,
    color: AppColors.steel.withValues(alpha: 0.15),
  );

  static Widget detailLine(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.steel),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 13,
                color: AppColors.steel,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
