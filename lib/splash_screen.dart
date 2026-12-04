import 'package:flutter/material.dart';
import 'core/constants/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  void _navigateToLogin() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.commandCentreText, AppColors.navActive],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo1.png',
                width: width * 0.75,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              const Text(
                'SALES COMPANION',
                style: TextStyle(
                  fontFamily: 'IBM Plex Mono',
                  color: Color(0xFFD8E1FF),
                  fontSize: 13,
                  letterSpacing: 2.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'core/constants/app_theme.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _navigateToLogin();
//   }

//   void _navigateToLogin() async {
//     await Future.delayed(const Duration(milliseconds: 2500));
//     if (mounted) {
//       Navigator.pushReplacementNamed(context, '/login');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [AppColors.commandCentreText, AppColors.navActive],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white.withValues(alpha: 0.15),
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: Image(
//                     image: AssetImage('assets/images/logo1.png'),
//                     width: width * 0.5,
//                     //width: 100,
//                     // height: 50,
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 const Text(
//                   'SALES COMPANION',
//                   style: TextStyle(
//                     fontFamily: 'IBM Plex Mono',
//                     color: Color(0xFFD8E1FF),
//                     fontSize: 10.5,
//                     letterSpacing: 1,
//                   ),
//                 ),
//               ],
//             ),
//             // Positioned(
//             //   bottom: 46,
//             //   child: Row(
//             //     children: List.generate(3, (i) {
//             //       return Container(
//             //         margin: const EdgeInsets.symmetric(horizontal: 3),
//             //         width: 7,
//             //         height: 7,
//             //         decoration: BoxDecoration(
//             //           shape: BoxShape.circle,
//             //           color: i == 0
//             //               ? Colors.white
//             //               : Colors.white.withValues(alpha: 0.4),
//             //         ),
//             //       );
//             //     }),
//             //   ),
//             // ),
//           ],
//         ),
//       ),
//     );
//   }
// }
