import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:kutchina/core/constants/app_theme.dart';
import 'package:kutchina/core/network/masters_api.dart';
import 'package:kutchina/core/services/api_services.dart';

const accent = AppColors.buttonGradientStart;

void showUpdateStatusDialog(BuildContext context, Map<String, dynamic> task) {
  // print("Task receive in status update page ${task}");
//   const encoder = JsonEncoder.withIndent('  ');
// print("Task receive in status update page:\n${encoder.convert(task)}");
  showDialog(
    context: context,
    builder: (_) => UpdateStatusDialog(task: task),
  );
}

class UpdateStatusDialog extends StatefulWidget {
  final Map<String, dynamic> task;
  const UpdateStatusDialog({super.key, required this.task});

  @override
  State<UpdateStatusDialog> createState() => _UpdateStatusDialogState();
}

class _UpdateStatusDialogState extends State<UpdateStatusDialog> {
  final changingReasonController = TextEditingController();
  List<Disposition> dispositions = [];
  List<Subdisposition> allSubs = [];
  String? selectedDispositionId;
  String? selectedSubId;
  bool loading = true;
  bool submitting = false;
  String? error;
  DateTime? followUpDate;

  @override
  void initState() {
    super.initState();
    _loadDispositions();
  }

  Future<void> _loadDispositions() async {
    try {
      final fetchedDispositionsList = await Disposition.fetchDisposition();
      final fetchedSubdispositionsList =
          await Subdisposition.fetchSubdisposition();

      if (!mounted) return;
      setState(() {
        dispositions = fetchedDispositionsList;
        allSubs = fetchedSubdispositionsList;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  List<Subdisposition> get filteredSubs => selectedDispositionId == null
      ? []
      : allSubs.where((s) => s.dispositionId == selectedDispositionId).toList();

  // Submit enabled only when required selections are made
  bool get _canSubmit {
    if (loading || submitting || selectedDispositionId == null) return false;
    if (filteredSubs.isNotEmpty && selectedSubId == null) return false;
    if (_isFollowUp &&
        (followUpDate == null ||
            changingReasonController.text.trim().isEmpty)) {
      return false;
    }
    return true;
  }

  // For follow Up date
  bool get _isFollowUp {
    if (selectedDispositionId == null) return false;
    final d = dispositions.where((d) => d.id == selectedDispositionId);
    return d.isNotEmpty && d.first.name.trim().toLowerCase() == 'follow up';
  }

  // Date Time picker for follow up date
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: followUpDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(
          context,
        ).copyWith(colorScheme: ColorScheme.light(primary: accent)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => followUpDate = picked);
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  void _close() => Navigator.of(context).pop();

  Map<String, dynamic> get _submissionData => {
        'dispositionId': selectedDispositionId,
        'subDispositionId': selectedSubId,
        'followUpDate': followUpDate?.toIso8601String(),
        'changingReason': changingReasonController.text.trim(),
      };

  Future<void> _submit() async {
    setState(() => submitting = true);
    try {
      if (!mounted) return;
      final response = await ApiService.instance.patch(
              '/api/v1/task/tasks/${widget.task['id'] }/',
              data: _submissionData,
            );
        if(response.statusCode == 200){
          print("Status update successful");
        }
        else{
          print("Status update failed with status code: ${response.statusCode}");
        }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        submitting = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final subs = filteredSubs;

    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ───────── Header ─────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.sync_alt_rounded,
                      size: 20,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Update Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: submitting ? null : _close,
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: AppColors.ink,
                    splashRadius: 20,
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.line),

            // ───────── Body ─────────
            Flexible(
              child: loading
                  ? const SizedBox(
                      height: 140,
                      child: Center(
                        child: CircularProgressIndicator(color: accent),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Disposition'),
                          DropdownButtonFormField2<String>(
                            value: selectedDispositionId,
                            isExpanded: true,
                            decoration: _fieldDecoration('Select disposition'),
                            hint: const Text('Select disposition'),
                            iconStyleData: const IconStyleData(
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.ink,
                              ),
                            ),
                            dropdownStyleData: DropdownStyleData(
                              maxHeight: 250,
                             // width: 300,
                              offset: const Offset(0, -4),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: dispositions
                                .map(
                                  (d) => DropdownMenuItem<String>(
                                    value: d.id,
                                    child: Text(
                                      d.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: submitting
                                ? null
                                : (val) => setState(() {
                                    selectedDispositionId = val;
                                    selectedSubId = null;
                                    followUpDate = null;
                                    changingReasonController.clear();
                                  }),
                          ),

                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            alignment: Alignment.topCenter,
                            child:
                                (selectedDispositionId != null &&
                                    subs.isNotEmpty)
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 18),
                                      _label('Sub Disposition'),
                                      DropdownButtonFormField2<String>(
                                        key: ValueKey(
                                          selectedDispositionId,
                                        ), // subdisposition rebuild when disposition changes
                                        value: selectedSubId,
                                        isExpanded: true,
                                        decoration: _fieldDecoration(
                                          'Select sub disposition',
                                        ),
                                        hint: const Text(
                                          'Select sub disposition',
                                        ),
                                        iconStyleData: const IconStyleData(
                                          icon: Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        dropdownStyleData: DropdownStyleData(
                                          maxHeight: 250,
                                          offset: const Offset(0, -4),
                                          decoration: BoxDecoration(
                                            color: AppColors.white,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        items: subs
                                            .map(
                                              (s) => DropdownMenuItem<String>(
                                                value: s.id,
                                                child: Text(
                                                  s.name,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: submitting
                                            ? null
                                            : (val) => setState(
                                                () => selectedSubId = val,
                                              ),
                                      ),
                                    ],
                                  )
                                : const SizedBox(width: double.infinity),
                          ),

                          // Follow up date (animated in/out)
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            alignment: Alignment.topCenter,
                            child: _isFollowUp
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 18),
                                      _label('Follow Up Date'),
                                      InkWell(
                                        onTap: submitting ? null : _pickDate,
                                        borderRadius: BorderRadius.circular(12),
                                        child: InputDecorator(
                                          decoration:
                                              _fieldDecoration(
                                                'Select date',
                                              ).copyWith(
                                                suffixIcon: const Icon(
                                                  Icons.calendar_today_rounded,
                                                  size: 18,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                          child: Text(
                                            followUpDate == null
                                                ? 'Select date'
                                                : _fmt(followUpDate!),
                                            style: TextStyle(
                                              color: followUpDate == null
                                                  ? AppColors.steelLight
                                                  : AppColors.ink,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 18),

                                      _label('Changing Reason'),
                                      TextField(
                                        controller: changingReasonController,
                                        enabled: !submitting,
                                        maxLines: 3,
                                        minLines: 3,
                                        maxLength: 250,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        onChanged: (_) => setState(() {}),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.ink,
                                        ),
                                        decoration: _fieldDecoration(
                                          'Enter reason for changing',
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox(width: double.infinity),
                          ),

                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
            ),

            // ───────── Actions ─────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: submitting ? null : _close,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _gradientSubmitButton()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────── Helpers ─────────

  Widget _gradientSubmitButton() {
    final enabled = _canSubmit && !submitting;
    final radius = BorderRadius.circular(12);

    return Opacity(
      opacity: (_canSubmit || submitting) ? 1 : 0.6,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: AppColors.buttonGradient,
          borderRadius: radius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? _submit : null,
            borderRadius: radius,
            child: Center(
              child: submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text(
                      'Submit',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 2),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    ),
  );

  InputDecoration _fieldDecoration(String hint) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.steelLight, fontSize: 14),
      filled: true,
      fillColor: AppColors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: border(AppColors.line),
      disabledBorder: border(AppColors.line),
      focusedBorder: border(accent, 1.6),
    );
  }
}
