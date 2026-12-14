import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_form_screen.dart';

class _RequestType {
  const _RequestType({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}

class RequestTypeScreen extends StatefulWidget {
  const RequestTypeScreen({super.key});

  @override
  State<RequestTypeScreen> createState() => _RequestTypeScreenState();
}

class _RequestTypeScreenState extends State<RequestTypeScreen> {
  late final List<_RequestType> _types = [

    _RequestType(
      title: 'CREDIT LIMIT INCREASE',
      subtitle: 'For a dealer',
      icon: Icons.account_balance_wallet_outlined,
      onTap: () => _open(RequestType.credit),
    ),
    _RequestType(
      title: 'EXPENSE CLAIM',
      subtitle: 'Travel, event, other',
      icon: Icons.receipt_long_outlined,
      onTap: () => _open(RequestType.expense),
    ),
    _RequestType(
      title: 'LEAVE REQUEST',
      subtitle: 'Apply for leave',
      icon: Icons.beach_access_outlined,
      onTap: () => _open(RequestType.leave),
    ),
  ];

  void _open(RequestType type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateRequestScreen(type: type)),
    );
    debugPrint('Selected request type: $type');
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
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + kToolbarHeight + 12,
            16,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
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
                      Icons.post_add_rounded,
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
                            Icons.task_alt_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'New Request',
                                style: TextStyle(
                                  fontFamily: AppFonts.display,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'What would you like to request?',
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
            const SizedBox(height: 18),
            _RequestCard(types: _types),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.types});

  final List<_RequestType> types;
  static const _colors = [
    Color(0xFF0B57D0), // blue
    Color(0xFF12B886), // green
    Color(0xFFE8651F), // orange
    Color(0xFF9423CC), // purple
    Color(0xFFD6336C), // pink
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < types.length; i++) ...[
          _RequestTile(type: types[i], color: _colors[i % _colors.length]),
          if (i != types.length - 1) const SizedBox(height: 15),
        ],
      ],
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.type, required this.color});
  final _RequestType type;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color, width: 1),
      ),
      child: InkWell(
        onTap: type.onTap,
        splashColor: color.withOpacity(0.10),
        highlightColor: color.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
          child: Row(
            children: [
              // Leading icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(type.icon, size: 20, color: AppColors.white),
              ),
              const SizedBox(width: 14),
              // Title + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.title,
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      type.subtitle,
                      style: TextStyle(
                        fontFamily: AppFonts.body,
                        fontSize: 12,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF1F8),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
