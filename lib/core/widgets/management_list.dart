import 'package:flutter/material.dart';
import 'package:sales_pilot_pro/core/constants/app_theme.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/widgets/app_background.dart';
import 'package:sales_pilot_pro/core/widgets/app_bar.dart';
import 'package:sales_pilot_pro/core/widgets/app_bottom_nav.dart';

class ManagementList<T> extends StatefulWidget {
  const ManagementList({
    super.key,
    required this.title,
    required this.subtitle,
    required this.itemsLabel,
    required this.newLabel,
    required this.createLabel,
    required this.emptyMessage,
    required this.loadError,
    required this.loadItems,
    required this.createPage,
    required this.itemBuilder,
    required this.showBottomNav,
  });

  final String title;
  final String subtitle;
  final String itemsLabel;
  final String newLabel;
  final String createLabel;
  final String emptyMessage;
  final String loadError;
  final Future<List<T>> Function() loadItems;
  final WidgetBuilder createPage;
  final Widget Function(
    T item,
    Color accent,
    Future<void> Function(WidgetBuilder) openForm,
  )
  itemBuilder;
  final bool showBottomNav;

  @override
  State<ManagementList<T>> createState() => _ManagementListState<T>();
}

class _ManagementListState<T> extends State<ManagementList<T>> {
  List<T> _items = [];
  bool _loading = true;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.loadItems();
      if (!mounted || requestId != _requestId) return;
      setState(() => _items = items);
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = error is ApiException ? error.message : widget.loadError;
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openCreate() => _openForm(widget.createPage);

  Future<void> _openForm(WidgetBuilder builder) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: builder),
    );
    if (!mounted) return;
    if (result != null) await _loadItems();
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
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
          ),
          child: RefreshIndicator(
            onRefresh: _loadItems,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 84),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 19,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.buttonGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: AppFonts.display,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.itemsLabel,
                        style: const TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${_items.length} total',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 42),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  _messageCard(
                    icon: Icons.cloud_off_outlined,
                    message: _error!,
                    action: TextButton(
                      onPressed: _loadItems,
                      child: const Text('Try again'),
                    ),
                  )
                else if (_items.isEmpty)
                  _messageCard(
                    icon: Icons.task_alt_outlined,
                    message: widget.emptyMessage,
                  )
                else
                  ..._items.asMap().entries.map(
                    (entry) => widget.itemBuilder(
                      entry.value,
                      entry.key.isEven
                          ? AppColors.aiBlue
                          : AppColors.dayEndIconBg,
                      _openForm,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.regionBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(widget.newLabel),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? const AppBottomNav(backgroundColor: Colors.white)
          : null,
    );
  }

  Widget _createButton() => SizedBox(
    height: 56,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.buttonGradient,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: _openCreate,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_circle_outline, color: Colors.white),
              const SizedBox(width: 9),
              Text(
                widget.createLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: AppFonts.display,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _messageCard({
    required IconData icon,
    required String message,
    Widget? action,
  }) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Icon(icon, size: 32, color: AppColors.regionBlue),
        const SizedBox(height: 9),
        Text(message, textAlign: TextAlign.center),
        ?action,
      ],
    ),
  );
}

class ManagementRecordCard extends StatelessWidget {
  const ManagementRecordCard({
    super.key,
    required this.accent,
    required this.child,
  });

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: accent, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C0B2752),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(padding: const EdgeInsets.all(8.0), child: child),
      ),
    );
  }

  static Widget tag(String text, Color background, Color foreground) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: foreground,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
