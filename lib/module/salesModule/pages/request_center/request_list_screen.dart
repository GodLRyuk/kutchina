import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/module/salesModule/models/request_model.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_details_screen.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/request_center/request_list_elements.dart';


class RequestListScreen extends StatefulWidget {
  final String type;

  const RequestListScreen({super.key, required this.type});

  @override
  State<RequestListScreen> createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> {
  final List<RequestModel> _requests = const [
    RequestModel(
      id: 'CRD-2214',
      title: 'Credit · CRD-2214',
      subTitle: 'Shree Electricals · ₹4.2L',
      raisedBy: 'Anita Ghosh',
      amount: 42000,
      requestedAmount: 1000000,
      type: RequestType.credit,
    ),
    RequestModel(
      id: 'EX-771',
      title: 'Expense · EX-771',
      subTitle: 'Travel · ₹3,200',
      raisedBy: 'Anita Ghosh',
      amount: 3200,
      type: RequestType.expense,
    ),
    RequestModel(
      id: 'LV-90',
      title: 'Leave · LV-90',
      subTitle: '12–14 Dec',
      raisedBy: 'Suresh Iyer',
      type: RequestType.leave,
    ),
  ];

  List<RequestModel> get _filtered =>
      _requests.where((r) => r.type.name == widget.type.toLowerCase()).toList();

  @override
  Widget build(BuildContext context) {
    final (bannerTitle, bannerSubtitle) = switch (widget.type) {
      'leave' => ('Leave Requests', 'View and manage your leave applications'),
      'expense' => ('Credit Requests', 'View and track customer credit requests'),
      _ => ('Add Expense', 'Claim your work-related expenses'),
    };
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
                            Icons.edit_document,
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
                                bannerTitle,
                                style: TextStyle(
                                  fontFamily: AppFonts.display,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                bannerSubtitle,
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

            const SizedBox(height: 20),

            for (final (i, r) in _filtered.indexed)
              RequestListElements.requestTile(
                title: r.title,
                subtitle: r.subTitle,
                index: i,
                onTap: () {
                  Navigator.push(
                    context,
                    (MaterialPageRoute(
                      builder: (context) => RequestDetailsScreen(request: r),
                    )),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
