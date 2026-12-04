import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/network/masters_api.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/services/target_milestone_notification_service.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_widgets.dart';
import 'package:sales_pilot_pro/core/widgets/skeleton_loader.dart';
import 'package:sales_pilot_pro/module/salesModule/models/visit_model.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/notification/notification.dart';
import 'package:provider/provider.dart';

class TodayVisitsScreen extends StatefulWidget {
  const TodayVisitsScreen({super.key});

  @override
  State<TodayVisitsScreen> createState() => _TodayVisitsScreenState();
}

class _TodayVisitsScreenState extends State<TodayVisitsScreen> {
  static const int _pageSize = 10;

  List<VisitEntry> _visits = [];
  final ScrollController _scrollController = ScrollController();
  DateTime _selectedDate = DateTime.now();
  int _visibleCount = _pageSize;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  List<TargetMilestoneNotification> _targetNotifications = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadVisits();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loading || _loadingMore) return;
    if (_scrollController.position.extentAfter < 250 &&
        _visibleCount < _visits.length) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _visibleCount = (_visibleCount + _pageSize).clamp(0, _visits.length);
      _loadingMore = false;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(selected.year, selected.month, selected.day);
      _visibleCount = _pageSize;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    await _loadVisits();
  }

  Future<void> _loadVisits() async {
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
    });
    try {
      final date = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final visits = await VisitService.fetchAllVisits(date: date);
      if (!mounted) return;
      setState(() {
        _visits = visits;
        _visibleCount = _pageSize;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load visits.';
        _loading = false;
      });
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
                  'Your Visits',
                  style: TextStyle(
                    fontFamily: AppFonts.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.commandCentreText,
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadVisits,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                            ),
                            label: Text(
                              DateFormat('d MMM yyyy').format(_selectedDate),
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: _buildVisitList()),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitList() {
    if (_loading) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [SkeletonLoader(rows: 5)],
      );
    }
    if (_error != null) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 240,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(
                    onPressed: _loadVisits,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    if (_visits.isEmpty) {
      return ListView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 280,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.event_busy_outlined,
                    size: 42,
                    color: AppColors.steelLight,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No visits recorded on ${DateFormat('d MMM yyyy').format(_selectedDate)}.',
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final visibleCount = _visibleCount.clamp(0, _visits.length);
    final hasMore = visibleCount < _visits.length;
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: visibleCount + (hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index >= visibleCount) {
          return _loadingMore
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : const SizedBox(height: 1);
        }
        return _visitTile(_visits[index]);
      },
    );
  }

  Widget _visitTile(VisitEntry visit) {
    final status = visit.syncFailed
        ? 'Sync failed'
        : visit.isPendingSync
        ? 'Pending sync'
        : visit.timeLabel.isEmpty
        ? 'Today'
        : visit.timeLabel;
    final statusColor = visit.syncFailed
        ? AppColors.redDark
        : visit.isPendingSync
        ? AppColors.amberDark
        : AppColors.regionCyan;
    final statusBackground = visit.syncFailed
        ? AppColors.redLight
        : visit.isPendingSync
        ? AppColors.amberLight
        : const Color(0xFFE4F8F7);

    return AppWidgets.buildCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.aiBlueBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: AppColors.regionBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        visit.visitorName.isEmpty
                            ? 'Dealer visit'
                            : visit.visitorName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (visit.purpose.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    visit.purpose,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.steel,
                    ),
                  ),
                ],
                if (visit.address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    visit.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.steel,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
