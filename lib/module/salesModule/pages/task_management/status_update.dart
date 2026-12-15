import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';

const accent = AppColors.buttonGradientStart;

void showUpdateStatusDialog(BuildContext context, Map<String, dynamic> task) {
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
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _close() => Navigator.of(context).pop();

  Map<String, dynamic> get _submissionData => {
    'disposition_id': selectedDispositionId,
    'sub_disposition_id': selectedSubId,
    'follow_up_date': followUpDate == null ? null : _fmt(followUpDate!),
    'follow_reason': changingReasonController.text.trim(),
  };

  // Future<void> _submit() async {
  //   print("date is ${followUpDate}");
  //   setState(() => submitting = true);
  //   try {
  //     if (!mounted) return;
  //     final response = await ApiService.instance.patch(
  //       '/api/v1/task/tasks/${widget.task['id']}/status/',
  //       data: _submissionData,
  //     );
  //     if (response.statusCode == 200) {
  //       print("Status update successful");
  //       Navigator.of(context).pop(true);
  //     } else {
  //       setState(() {
  //         submitting = false;

  //       });
  //     }
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() {
  //       submitting = false;
  //       error = e.toString();
  //     });
  //   }

  // }

  Future<void> _submit() async {
    setState(() => submitting = true);
    try {
      final response = await ApiService.instance.patch(
        '/api/v1/task/tasks/${widget.task['id']}/status/',
        data: _submissionData,
      );
      if (response.statusCode == 200) {
        if (!mounted) return;
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => submitting = false);

      String message = 'Something went wrong';

      if (e is ApiException) {
        message = e.message; // default message
        final data = e.data;
        if (data is Map && data.isNotEmpty) {
          final first = data.values.first;
          message = first is List ? first.first.toString() : first.toString();
        }
      }

      _showErrorDialog(message);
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

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "Can't update status",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                height: 46,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: (){
                      Navigator.pop(ctx);
                     Navigator.pop(context); 
                    
                    },
                    child: const Center(
                      child: Text(
                        'Got it',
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
            ],
          ),
        ),
      ),
    );
  }
}
