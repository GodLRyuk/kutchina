import 'package:sales_pilot_pro/core/offline/connectivity_service.dart';
import 'package:sales_pilot_pro/core/offline/sync_service.dart';
import 'package:sales_pilot_pro/core/provider/auth_provider.dart';
import 'package:sales_pilot_pro/core/provider/category_provider.dart';
import 'package:sales_pilot_pro/core/provider/distributor_provider.dart';
import 'package:sales_pilot_pro/core/provider/retailer_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

List<SingleChildWidget> appProviders() {
  return [
    ChangeNotifierProvider<ConnectivityService>.value(
      value: ConnectivityService.instance,
    ),
    ChangeNotifierProvider<SyncService>.value(value: SyncService.instance),
    ChangeNotifierProvider<DistributorProvider>(
      create: (_) => DistributorProvider(),
    ),

    ChangeNotifierProvider<RetailerProvider>(create: (_) => RetailerProvider()),
    ChangeNotifierProvider<CategoryProvider>(create: (_) => CategoryProvider()),
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider()..loadFromStorage(),
    ),
  ];
}
