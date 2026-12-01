import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/app_user.dart';
import 'resources/theme.dart';
import 'screens/admin/admin_page.dart';
import 'screens/auth/intro_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/firebase_service.dart';
import 'widgets/user_bottom_nav_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Make system status bar & bottom navigation bar transparent (no black bar)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  await FirebaseService.initialize();

  runApp(const PGFinderApp());
}

class PGFinderApp extends StatelessWidget {
  const PGFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PG Finder',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) {
      return const IntroScreen();
    }

    return FutureBuilder<AppUser?>(
      future: AuthService.instance.getCurrentUserProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        final appUser = snapshot.data;
        if (appUser == null) {
          return const IntroScreen();
        }
        if (appUser.isBlocked) {
          AuthService.instance.signOut();
          return const IntroScreen();
        }

        // Seed sample data once an authenticated user enters the app
        DatabaseService.instance.seedInitialDataIfEmpty();

        if (appUser.isAdmin) {
          return const AdminPage();
        } else if (appUser.isOwner) {
          return const OwnerDashboardPage();
        } else {
          return const BottomNavScreen();
        }
      },
    );
  }
}
