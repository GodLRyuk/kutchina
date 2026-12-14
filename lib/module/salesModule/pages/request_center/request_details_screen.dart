import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales_pilot_pro/core/auth/app_roles.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/module/salesModule/models/request_model.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_details_elements.dart';

class RequestDetailsScreen extends StatefulWidget {
  final RequestModel request;
  const RequestDetailsScreen({super.key, required this.request});

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  RequestModel get requestData => widget.request;

  final TextEditingController _remarksCtrl = TextEditingController();
  String? _decision; // 'approve' | 'reject'

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  void _escalate() => setState(() => _decision = 'escalate');
  void _reject() => setState(() => _decision = 'reject');
  void _approve() => setState(() => _decision = 'approve');
  void _onRemarksChanged() => setState(() {});

  void _submit() {
    final remarks = _remarksCtrl.text.trim();

    if (_decision == null) {
      _snack('Please select Approve or Reject');
      return;
    }
    if (_decision == 'reject' && remarks.isEmpty) {
      _snack('Remarks are required to reject');
      return;
    }
    // TODO: call your API here
    debugPrint('Submit decision: $_decision, remarks: $remarks');
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isSalesExecutive = auth.role == AppRole.salesExec;
    final isHod = auth.role == AppRole.hod;
    final isManager =
        auth.role == AppRole.salesHead ||
        auth.role == AppRole.branchManager ||
        auth.role == AppRole.areaSalesManager ||
        auth.role == AppRole.hod;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.brand(
        centerImage: const AssetImage('assets/images/logo.jpg'),
        showBackButton: Navigator.of(context).canPop(),
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: _buildBody(isSalesExecutive, isHod),
          ),
        ),
      ),
    );
  }

  /// Request type decides which form opens.
  Widget _buildBody(bool isSalesExecutive, bool isHod) {
    switch (requestData.type) {
      case RequestType.leave:
        return RequestElements.leaveView(
          request: requestData,
          decision: _decision,
          remarksCtrl: _remarksCtrl,
          onReject: _reject,
          onRemarksChanged: _onRemarksChanged,
          onSubmit: _submit,
          isSalesExecutive: isSalesExecutive,
          onApprove: _approve,
        );

      case RequestType.credit:
        return RequestElements.creditView(
          request: requestData,
          decision: _decision,
          remarksCtrl: _remarksCtrl,
          onEscalate: _escalate,
          onReject: _reject,
          onRemarksChanged: _onRemarksChanged,
          onSubmit: _submit,
          isSalesExecutive: isSalesExecutive,
          isHod: isHod,
          onApprove: _approve,
        );

      case RequestType.expense:
        return RequestElements.expenseView(
          request: requestData,
          decision: _decision,
          remarksCtrl: _remarksCtrl,
          onEscalate: _escalate,
          onReject: _reject,
          onRemarksChanged: _onRemarksChanged,
          onSubmit: _submit,
          isSalesExecutive: isSalesExecutive,
          isHod: isHod,
          onApprove: _approve,
        );
    }
  }
}
