import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/offline/sync_service.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/services/target_milestone_notification_service.dart';
import 'package:sales_pilot_pro/core/utils/dialog_box.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_widgets.dart';
import 'package:sales_pilot_pro/module/salesModule/models/product_model.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/notification/notification.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  final String orderType;
  final String entityName;
  // final Product product;
  // final int qty;
  final String entityId;
  final List<Map<String, dynamic>> items;

  const CartScreen({
    super.key,
    required this.orderType,
    required this.entityName,
    // required this.product,
    // required this.qty,
    required this.entityId,
    required this.items,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _placingOrder = false;
  List<TargetMilestoneNotification> _targetNotifications = [];

  Future<void> _placeOrder() async {
    if (_placingOrder) return;
    setState(() => _placingOrder = true);

    SubmitResult result;
    try {
      result = await OrderService.placeOrder(
        orderType: widget.orderType,
        entityId: widget.entityId,
        items: widget.items,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      await showCheckInRequiredDialogall(
        context,
        title: 'Order failed',
        message: e.message,
        buttonLabel: 'Retry',
        icon: Icons.error_outline,
      );
      return;
    } catch (_) {
      if (!mounted) return;
      await showCheckInRequiredDialogall(
        context,
        title: 'Order failed',
        message:
            'There was an error while placing your order. Please try again later.',
        buttonLabel: 'Retry',
        icon: Icons.error_outline,
      );
      return;
    } finally {
      if (mounted) setState(() => _placingOrder = false);
    }

    if (!mounted) return;
    final queued = result == SubmitResult.queued;
    final ok = await showCheckInRequiredDialogall(
      context,
      title: queued ? 'Saved offline' : 'Order placed',
      message: queued
          ? 'No internet right now. Your order for ${widget.entityName} is saved on this phone and will be sent automatically when the connection returns.'
          : 'Your order for ${widget.entityName} has been created successfully. You can track it from My Orders.',
      buttonLabel: 'Done',
      icon: queued ? Icons.cloud_upload_outlined : Icons.check_circle_outline,
    );
    if (ok && mounted) {
      Navigator.popUntil(context, (r) => r.isFirst);
    }
  }

  Future<void> _openTargetNotifications() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null || userId.isEmpty) return;
    final notifications = await TargetMilestoneNotificationService.markAllRead(
      userId,
    );

    if (!mounted) return;
    setState(() => _targetNotifications = notifications);
    await NotificationScreen.show(context, notifications);
  }

  @override
  Widget build(BuildContext context) {
    // final subtotal = widget.product.price * widget.qty;
    // final total = subtotal;
    double subtotal = 0;
    for (final item in widget.items) {
      final Product p = item['product'];
      int qty = item['qty'];
      subtotal += p.price * qty;
    }
    final total = subtotal;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.brand(
        showBackButton: true,
        centerImage: const AssetImage('assets/images/logo.jpg'),
        actions: [
          IconButton(
            onPressed: _openTargetNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_targetNotifications.any(
                  (notification) => !notification.isRead,
                ))
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 22, top: 8),
                child: Text(
                  'Order Details',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.commandCentreText,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppWidgets.buildStaticField(
                        label: widget.orderType == 'Distributor'
                            ? 'Ordering for distributor'
                            : 'Ordering for retailer',
                        value: widget.entityName,
                      ),
                      const SizedBox(height: 15),
                      ...widget.items.asMap().entries.map(
                        (e) => _itemCard(
                          e.value,
                          e.key.isEven
                              ? AppColors.aiBlue
                              : AppColors.dayEndIconBg,
                        ),
                      ),

                      //...widget.items.map(_itemCard),
                      const SizedBox(height: 4),
                      _totalRow('Subtotal', subtotal),
                      const Divider(height: 24, color: AppColors.line),
                      _totalRow(
                        'Total',
                        total,
                        bold: true,
                        color: AppColors.commandCentreText,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 1, 20, 40),
                decoration: const BoxDecoration(
                  color: AppColors.paper,
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: AppWidgets.buildButton(
                  _placingOrder ? 'Placing order...' : 'Place order →',
                  onTap: _placingOrder ? null : _placeOrder,
                  loading: _placingOrder,
                  variant: AppButtonVariant.gradient,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemCard(Map<String, dynamic> item, Color accent) {
    final Product p = item['product'];
    final int qty = item['qty'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name,
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '₹${p.price.toStringAsFixed(2)} × $qty',
                style: const TextStyle(
                  fontFamily: AppFonts.mono,
                  fontSize: 11,
                  color: AppColors.steel,
                ),
              ),
            ],
          ),
          Text(
            '₹${(p.price * qty).toStringAsFixed(2)}',
            style: const TextStyle(
              fontFamily: AppFonts.mono,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    String label,
    double value, {
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 13.5 : 11.5,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontFamily: bold ? AppFonts.display : null,
              color: bold ? AppColors.ink : AppColors.steel,
            ),
          ),
          Text(
            '${value < 0 ? '−' : ''}₹${value.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontFamily: AppFonts.mono,
              fontSize: bold ? 13.5 : 11.5,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color ?? AppColors.steel,
            ),
          ),
        ],
      ),
    );
  }
}
