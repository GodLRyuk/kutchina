import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sales_pilot_pro/core/offline/connectivity_service.dart';
import 'package:sales_pilot_pro/core/offline/offline_banner.dart';
import 'package:sales_pilot_pro/core/offline/pending_sync_screen.dart';
import 'package:sales_pilot_pro/core/offline/sync_service.dart';
import 'package:sales_pilot_pro/core/provider/app_providers.dart';
import 'package:sales_pilot_pro/core/services/api_services.dart';
import 'package:sales_pilot_pro/core/services/notification_service.dart';
import 'package:sales_pilot_pro/firebase_options.dart';
import 'package:sales_pilot_pro/module/globalFeatures/otp/otp_screen.dart';
import 'package:sales_pilot_pro/module/salesModule/pages/features/feature_list_screen.dart';
import 'package:sales_pilot_pro/splash_screen.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'module/dashboard/role_home.dart';
import 'module/globalFeatures/auth/login_screen.dart';
import 'module/globalFeatures/auth/register_screen.dart';
import 'module/dashboard/role_dashboard_screen.dart';
import 'module/salesModule/pages/leads/leads_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
bool _sessionDialogVisible = false;


// Function to listen to background changes
// Future _firebaseBackgroundMessage(RemoteMessage message) async{
//   if(message.notification != null)
//   {
//     print("some notification receive");
//   }
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  //PushNotifications.init();
 // FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundMessage);

  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  ApiService.onSessionExpired = _showSessionExpiredDialog;
  // Offline support: watch the network first, then let the queue start
  // (it replays saved orders/visits as soon as the server is reachable).
  await ConnectivityService.instance.start();
  await SyncService.instance.start();
  runApp(MultiProvider(providers: appProviders(), child: KutchinaSalesApp()));
}

Future<void> _showSessionExpiredDialog() async {
  final context = appNavigatorKey.currentContext;
  if (context == null || _sessionDialogVisible) return;

  _sessionDialogVisible = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Session expired'),
        content: const Text(
          'Your session has expired. Please log in again to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );
            },
            child: const Text('Login again'),
          ),
        ],
      ),
    );
  } finally {
    _sessionDialogVisible = false;
  }
}

void _openQueueScreen() {
  appNavigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => const PendingSyncScreen()),
  );
}

class KutchinaSalesApp extends StatelessWidget {
  const KutchinaSalesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      //title: 'kutchina Sales Companion',
      title: 'Sales Pilot Pro Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Offline / syncing status strip on every screen.
      builder: (context, child) => OfflineShell(
        onOpenQueue: _openQueueScreen,
        child: child ?? const SizedBox.shrink(),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/otp': (context) => const OtpVerificationScreen(),
        '/dashboard': (context) => const RoleDashboardScreen(),
        '/home': (context) => const RoleHome(),
        '/leads': (context) => const LeadsScreen(),
        '/feature-list': (context) => const FeatureListScreen(),
      },
    );
  }
}
