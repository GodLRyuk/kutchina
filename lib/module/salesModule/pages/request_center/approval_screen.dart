import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_list_elements.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_list_screen.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_type_screen.dart';

class ApprovalScreen extends StatefulWidget {
  final bool showBottomNav;
  const ApprovalScreen({super.key, this.showBottomNav = true});

  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen> {
  final int _total = 8;
  final int _pending = 3;
  final int _approved = 4;

  Future<void> _requestTypeScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RequestTypeScreen()),
    );
  }

  void _openList(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RequestListScreen(type: type)),
    );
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
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.paddingOf(context).top + kToolbarHeight + 12,
                16,
                0,
              ),
              sliver: SliverToBoxAdapter(child: _summaryBox()),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'My Request',
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RequestListElements.requestTypeRow(
                        title: 'Leave',
                        subtitle: 'View all leaves',
                        icon: Icons.calendar_today_outlined,
                        color: AppColors.achievementIconBg,
                        iconBackground: AppColors.avatarBg2,
                        onTap: () => _openList('leave'),
                      ),
                      RequestListElements.requestTypeRow(
                        title: 'Expense',
                        subtitle: 'View all expenses',
                        icon: Icons.receipt_long_outlined,
                        color: AppColors.green,
                        iconBackground: AppColors.greenLight,
                        onTap: () => _openList('expense'),
                      ),
                      RequestListElements.requestTypeRow(
                        title: 'Credit',
                        subtitle: 'View all credits',
                        icon: Icons.credit_card,
                        color: AppColors.regionBlue,
                        iconBackground: AppColors.aiBlueChipBg,
                        onTap: () => _openList('credit'),
                      ),
                      const Spacer(),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _requestTypeScreen,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.regionBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'New request',
                          style: TextStyle(
                            fontFamily: AppFonts.body,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: AppColors.buttonGradient, // same colour as your old banner
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request Summary',
            style: TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 18),
          Row(
            children: [
              RequestListElements.statCard(
                count: '$_total',
                title: 'Total',
                color: AppColors.regionBlue,
              ),
              const SizedBox(width: 10),
              RequestListElements.statCard(
                count: '$_pending',
                title: 'Pending',
                color: AppColors.amberDark,
              ),
              const SizedBox(width: 10),
              RequestListElements.statCard(
                count: '$_approved',
                title: 'Approved',
                color: AppColors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
