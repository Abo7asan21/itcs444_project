import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_main_shell.dart';
import 'screens/owner/owner_main_shell.dart';
import 'services/auth_service.dart';
import 'services/firestore_seeder.dart';
import 'services/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase where a config exists; unsupported desktop targets
  // (linux/windows) throw UnsupportedError and fall back to local data.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseFirestore.instance.settings =
        const Settings(persistenceEnabled: true);
    await FirestoreSeeder().seedIfEmpty();
  } catch (e) {
    debugPrint('Firebase unavailable, running with local data: $e');
  }
  await AuthService().restoreSession();
  runApp(const RoastRadarApp());
}

/// Root application widget for RoastRadar Bahrain.
class RoastRadarApp extends StatelessWidget {
  const RoastRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();

    return ListenableBuilder(
      listenable: themeService,
      builder: (context, _) {
        return MaterialApp(
          title: 'RoastRadar Bahrain',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeService.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 350),
          home: const AuthGate(),
        );
      },
    );
  }
}

/// Dynamic Authentication Gate routing users based on role and login state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (!auth.isAuthenticated) {
          return const LoginScreen(key: ValueKey('login_screen'));
        }

        if (auth.isOwner) {
          return const OwnerMainShell(key: ValueKey('owner_shell'));
        }

        return const CustomerMainShell(key: ValueKey('customer_shell'));
      },
    );
  }
}
