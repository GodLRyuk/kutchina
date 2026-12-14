import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_bottom_nav.dart';
import 'package:sales_pilot_pro/core/widgets/form_widgets.dart';
import 'package:intl/intl.dart';

class ManagementForm extends StatelessWidget {
  const ManagementForm({
    super.key,
    required this.formKey,
    required this.header,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.submitting,
    required this.showBottomNav,
  });

  final GlobalKey<FormState> formKey;
  final Widget header;
  final Widget fields;
  final String submitLabel;
  final VoidCallback onSubmit;
  final bool submitting;
  final bool showBottomNav;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: false,
      extendBodyBehindAppBar: true,

      appBar: AppTopBar.brand(
        centerImage: const AssetImage('assets/images/logo.jpg'),
        showBackButton: true,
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
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 20),

                  fields,
                  const SizedBox(height: 21),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _actionButton(
                            submitting ? 'Creating…' : submitLabel,
                            onPressed: submitting ? null : onSubmit,
                            gradient: AppColors.buttonGradient,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _actionButton(
                            'Cancel',
                            onPressed: submitting
                                ? null
                                : () => Navigator.pop(context),
                            color: const Color(0xFF075092),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: showBottomNav
          ? const AppBottomNav(backgroundColor: Colors.white)
          : null,
    );
  }

  Widget _actionButton(
    String label, {
    required VoidCallback? onPressed,
    LinearGradient? gradient,
    Color? color,
  }) => SizedBox(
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

class ManagementFormFields {
  ManagementFormFields._();

  static Widget header(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        gradient: AppColors.buttonGradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: AppFonts.display,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  static Widget panel(List<Widget> fields) => Container(
    padding: const EdgeInsets.fromLTRB(18, 21, 18, 22),
    decoration: panelDecoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: fields,
    ),
  );

  static final panelDecoration = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.78),
    border: Border.all(color: const Color(0xFFE6E4E5)),
    borderRadius: BorderRadius.circular(22),
    boxShadow: const [
      BoxShadow(color: Color(0x100B2752), blurRadius: 18, offset: Offset(0, 7)),
    ],
  );

  static Widget dateField(
    BuildContext context, {
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FormWidgets.label(label, required: true),
      const SizedBox(height: 7),
      InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (context.mounted && date != null) onChanged(date);
        },
        child: InputDecorator(
          decoration: FormWidgets.inputDecoration().copyWith(
            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
          ),
          child: Text(DateFormat('dd MMM yyyy').format(value)),
        ),
      ),
    ],
  );
}
