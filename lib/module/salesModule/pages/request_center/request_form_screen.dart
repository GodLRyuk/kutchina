import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';

const _submitBlue = Color(0xFF1654CD);

enum RequestType { order, discount, credit, expense, leave }

enum FieldKind { text, multiline, number, dropdown, date, dateRange }

class FieldConfig {
  final String key;
  final String label;
  final FieldKind kind;
  final bool required;
  final List<String> options;

  const FieldConfig(
    this.key,
    this.label,
    this.kind, {
    this.required = true,
    this.options = const [],
  });
}

class RequestConfig {
  final String title;
  final String? note;
  final List<FieldConfig> fields;

  const RequestConfig({required this.title, required this.fields, this.note});
}

const _dealers = ['Shree Electricals', 'Ghosh Appliances'];
const _products = ['Chimney 90cm', 'Hob 4 burner'];

const Map<RequestType, RequestConfig> requestConfigs = {
  // For order
  RequestType.order: RequestConfig(
    title: 'Order Request',
    note: 'Place a new order.',
    fields: [
      FieldConfig(
        'dealer',
        'Dealer',
        FieldKind.dropdown,
        required: true,
        options: _dealers,
      ),
      FieldConfig(
        'product',
        'Product',
        FieldKind.dropdown,
        required: true,
        options: _products,
      ),
      FieldConfig('quantity', 'Quantity', FieldKind.number, required: true),
      FieldConfig('remarks', 'Remarks', FieldKind.multiline),
    ],
  ),

  // For discount request
  RequestType.discount: RequestConfig(
    title: 'Discount Request',
    note: 'Above policy limit. Goes to BM, then ASM / HOD.',
    fields: [
      FieldConfig(
        'dealer',
        'Dealer',
        FieldKind.dropdown,
        required: true,
        options: _dealers,
      ),
      FieldConfig(
        'category',
        'Product / category',
        FieldKind.dropdown,
        required: true,
        options: _products,
      ),
      FieldConfig(
        'discount',
        'Discount asked (%)',
        FieldKind.number,
        required: true,
      ),
      FieldConfig('reason', 'Reason', FieldKind.multiline, required: true),
    ],
  ),

  // For credit limit increase
  RequestType.credit: RequestConfig(
    title: 'Credit Limit Increase',
    note: 'Request a higher limit.',
    fields: [
      FieldConfig(
        'dealer',
        'Dealer',
        FieldKind.dropdown,
        required: true,
        options: _dealers,
      ),
      FieldConfig(
        'requestedLimit',
        'Requested limit (₹)',
        FieldKind.number,
        required: true,
      ),
    ],
  ),

  // For expense claim
  RequestType.expense: RequestConfig(
    title: 'Expense Claim',
    note: 'Claim travel, event or other expenses.',
    fields: [
      FieldConfig(
        'category',
        'Category',
        FieldKind.dropdown,
        required: true,
        options: ['Travel', 'Event', 'Other'],
      ),
      FieldConfig('amount', 'Amount (₹)', FieldKind.number, required: true),
      FieldConfig('date', 'Date', FieldKind.date, required: true),
      FieldConfig('reason', 'Reason', FieldKind.multiline, required: true),
    ],
  ),

  // For leave request
  RequestType.leave: RequestConfig(
    title: 'Leave Request',
    note: 'Goes to your reporting manager.',
    fields: [
      FieldConfig(
        'type',
        'Type',
        FieldKind.dropdown,
        required: true,
        options: ['Casual leave', 'Sick leave', 'Earned leave'],
      ),
      FieldConfig('range', 'From – To', FieldKind.dateRange, required: true),
      FieldConfig('reason', 'Reason', FieldKind.multiline, required: true),
      FieldConfig('cover', 'Cover person', FieldKind.text),
    ],
  ),
};

class CreateRequestScreen extends StatefulWidget {
  final RequestType type;
  const CreateRequestScreen({super.key, required this.type});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _values = {}; // what the user fills in
  bool _submitting = false;

  RequestConfig get _config =>
      requestConfigs[widget
          .type]!; // get the request from previous page's selected type

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return; // checks required fields
    setState(() => _submitting = true);
    print("_submitted value is $_submitting");

    final payload = {'type': widget.type.name, ..._values};
    debugPrint('SUBMIT: $payload');

    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Request submitted')));
    Navigator.of(context).pop();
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + kToolbarHeight + 12,
              16,
              MediaQuery.paddingOf(context).bottom + 24,
            ),
            children: [
              // For the top card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // shadow icon
                    Positioned(
                      right: 12,
                      bottom: 4,
                      child: Icon(
                        Icons.edit_note_rounded,
                        size: 80,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.edit_note_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _config.title,
                                  style: TextStyle(
                                    fontFamily: AppFonts.display,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  _config.note ?? '',
                                  style: TextStyle(
                                    fontFamily: AppFonts.body,
                                    fontSize: 14,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < _config.fields.length; i++) ...[
                      if (i > 0) const SizedBox(height: 24),
                      _buildField(_config.fields[i]),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'Submit',
                        onPressed: _submitting ? null : _submit,
                        gradient: AppColors.buttonGradient,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: 'Cancel',
                        onPressed: _submitting
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        color: const Color(0xFF075092),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Label on top, input below.
  Widget _labeled(FieldConfig f, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          f.required ? '${f.label} *' : f.label,
          style: const TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  InputDecoration _decoration(String hint, {Widget? suffixIcon}) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.steelLight),
      filled: true,
      fillColor: AppColors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      suffixIcon: suffixIcon,
      enabledBorder: border(AppColors.line),
      focusedBorder: border(_submitBlue),
      errorBorder: border(AppColors.red),
      focusedErrorBorder: border(AppColors.red),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  /// One tappable box used for date and date range.
  Widget _picker<T>(
    FieldConfig f, {
    required String hint,
    required IconData icon,
    required String Function(T) format,
    required Future<T?> Function() pick,
    required void Function(T) onPicked,
  }) {
    return FormField<T>(
      validator: (v) => f.required && v == null ? 'Cannot be empty' : null,
      builder: (state) {
        final hasValue = state.value != null;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final result = await pick();
            if (result != null) {
              // print("result is $result");
              state.didChange(result);
              onPicked(result);
            }
          },
          child: InputDecorator(
            decoration: _decoration(
              hint,
              suffixIcon: Icon(icon, size: 20, color: AppColors.steel),
            ).copyWith(errorText: state.errorText),
            child: Text(
              hasValue ? format(state.value as T) : hint,
              style: TextStyle(
                fontSize: 13,
                color: hasValue ? AppColors.ink : AppColors.steelLight,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildField(FieldConfig f) {
    String? requiredCheck(Object? v) =>
        f.required && (v == null || v.toString().trim().isEmpty)
        ? 'Cannot be empty'
        : null;

    final bodyStyle = Theme.of(context).textTheme.bodyMedium;

    switch (f.kind) {
      //FieldKind { text, multiline, number, dropdown, date, dateRange }

      case FieldKind.text:
      case FieldKind.multiline:
      case FieldKind.number:
        return _labeled(
          f,
          TextFormField(
            decoration: _decoration('Enter ${f.label.toLowerCase()}'),
            style: bodyStyle,
            keyboardType: f.kind == FieldKind.number
                ? TextInputType.number
                : TextInputType.text,
            minLines: f.kind == FieldKind.multiline ? 3 : 1,
            maxLines: f.kind == FieldKind.multiline ? 4 : 1,
            validator: requiredCheck,
            onChanged: (v) => _values[f.key] = v,
          ),
        );

      case FieldKind.dropdown:
        return _labeled(
          f,
          DropdownButtonFormField2<String>(
            isExpanded: true,
            decoration: _decoration('').copyWith(
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
            hint: const Text(
              'Select',
              style: TextStyle(fontSize: 13, color: AppColors.steelLight),
            ),
            style: bodyStyle,
            items: [
              for (final o in f.options)
                DropdownMenuItem<String>(value: o, child: Text(o)),
            ],
            validator: requiredCheck,
            onChanged: (v) => _values[f.key] = v,
            buttonStyleData: const ButtonStyleData(
              padding: EdgeInsets.symmetric(horizontal: 14),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.steel,
              ),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 250,
              offset: const Offset(0, -4), // small gap under the field
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
            ),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
        );

      case FieldKind.date:
        return _labeled(
          f,
          _picker<DateTime>(
            f,
            hint: 'Select date',
            icon: Icons.calendar_today_outlined,
            format: _fmt,
            pick: () => showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            ),
            onPicked: (d) => _values[f.key] = d.toIso8601String(),
          ),
        );

      case FieldKind.dateRange:
        return _labeled(
          f,
          _picker<DateTimeRange>(
            f,
            hint: 'Select dates',
            icon: Icons.date_range_outlined,
            format: (r) => '${_fmt(r.start)} – ${_fmt(r.end)}',
            pick: () => showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            ),
            onPicked: (r) {
              _values['from'] = r.start.toIso8601String();
              _values['to'] = r.end.toIso8601String();
            },
          ),
        );
    }
  }
}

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
