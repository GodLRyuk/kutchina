import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/widgets/management_list.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/target_pricing/create_target.dart';

class TargetPricingListScreen extends StatelessWidget {
  const TargetPricingListScreen({super.key});

  @override
  Widget build(BuildContext context) => ManagementList<TargetAssignment>(
    title: 'Target & Pricing',
    subtitle: 'View and create sales targets',
    itemsLabel: 'Targets',
    newLabel: 'New target',
    createLabel: 'Create new target',
    emptyMessage: 'No targets yet. Create a target to get started.',
    loadError: 'Unable to load targets',
    loadItems: OrderService.fetchAllTargets,
    createPage: (_) => const CreateTargetScreen(),
    itemBuilder: (target, accent, _) =>
        _TargetCard(target: target, accent: accent),
    showBottomNav: true,
  );
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.target, required this.accent});

  final TargetAssignment target;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final date = target.month;
    return ManagementRecordCard(
      accent: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  target.retailerName.isEmpty
                      ? 'Sales target'
                      : 'Retailer ${target.retailerName}',
                  style: const TextStyle(
                    fontFamily: AppFonts.display,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.regionBlue,
                  ),
                ),
              ),
              ManagementRecordCard.tag(
                NumberFormat.currency(
                  locale: 'en_IN',
                  symbol: '₹',
                ).format(target.amount),
                AppColors.amberLight,
                AppColors.amberDark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (target.categoryName.isNotEmpty)
            Text('Category ${target.categoryName}'),
          if (target.locationName.isNotEmpty)
            Text('Location ${target.locationName}'),
          if (date != null) ...[
            const SizedBox(height: 12),
            ManagementRecordCard.tag(
              'FY date ${DateFormat('dd MMM yyyy').format(date)}',
              AppColors.aiBlueBg,
              AppColors.regionBlue,
            ),
          ],
        ],
      ),
    );
  }
}
