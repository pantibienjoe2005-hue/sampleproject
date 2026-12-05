import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/diary_state.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const TalaArawanApp());
}

class TalaArawanApp extends StatefulWidget {
  const TalaArawanApp({super.key});

  @override
  State<TalaArawanApp> createState() => _TalaArawanAppState();
}

class _TalaArawanAppState extends State<TalaArawanApp> {
  late final DiaryController _diaryController;

  @override
  void initState() {
    super.initState();
    _diaryController = DiaryController();
  }

  @override
  void dispose() {
    _diaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DiaryProvider(
      controller: _diaryController,
      child: AnimatedBuilder(
        animation: _diaryController,
        builder: (context, _) {
          final isLoggedIn = Firebase.apps.isNotEmpty &&
              FirebaseAuth.instance.currentUser != null;

          return MaterialApp(
            title: 'TALA ARAWAN — Digital Diary',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(_diaryController.currentTheme),
            home: isLoggedIn ? const MainShellScreen() : const LoginScreen(),
            builder: (context, child) {
              final isDesktop = MediaQuery.of(context).size.width > 500;
              if (!isDesktop) {
                return child!;
              }

              // Responsive mobile frame layout for desktop and tablet screens
              return Scaffold(
                backgroundColor: const Color(
                  0xFF2E201B,
                ), // Cozy deep espresso backdrop
                body: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 430),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.4),
                        width: 2.0,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
