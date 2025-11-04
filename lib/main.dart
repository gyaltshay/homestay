import 'package:firebase_core/firebase_core.dart';
import 'package:homestay/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:homestay/providers/auth_provider.dart';
import 'package:homestay/screens/auth/login_screen.dart';
import 'package:homestay/screens/auth/register_screen.dart';
import 'package:homestay/screens/home/landing_screen.dart';
import 'package:homestay/utils/constants.dart';
import 'package:homestay/screens/shell/splash_screen.dart';
import 'package:homestay/screens/shell/onboarding_screen.dart';
import 'package:homestay/screens/guest/guest_home_screen.dart';
import 'package:homestay/screens/guest/guest_details_screen.dart';
import 'package:homestay/screens/guest/guest_bookings_screen.dart';
import 'package:homestay/screens/host/host_dashboard_screen.dart';
import 'package:homestay/screens/host/host_add_homestay_screen.dart';
import 'package:homestay/screens/host/host_listings_screen.dart';
import 'package:homestay/screens/admin/admin_dashboard_screen.dart';
import 'package:homestay/screens/admin/admin_verify_hosts_screen.dart';
import 'package:homestay/screens/admin/admin_users_screen.dart';
import 'package:homestay/screens/admin/admin_listings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Firestore settings - removed persistenceEnabled as it might cause offline errors
  // The app will work with online Firestore connections
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
      ],
      child: MaterialApp(
        title: 'Homestay Bhutan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          // Shell
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.onboarding: (context) => const OnboardingScreen(),

          // Auth
          LoginScreen.routeName: (context) => const LoginScreen(),
          RegisterScreen.routeName: (context) => const RegisterScreen(),

          // Back-compat landing
          LandingScreen.routeName: (context) => const LandingScreen(),

          // Guest
          AppRoutes.guestHome: (context) => const GuestHomeScreen(),
          AppRoutes.guestDetails: (context) => const GuestDetailsScreen(),
          AppRoutes.guestBookings: (context) => const GuestBookingsScreen(),

          // Host
          AppRoutes.hostDashboard: (context) => const HostDashboardScreen(),
          AppRoutes.hostAdd: (context) => const HostAddHomestayScreen(),
          AppRoutes.hostListings: (context) => const HostListingsScreen(),

          // Admin
          AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
          AppRoutes.adminVerify: (context) => const AdminVerifyHostsScreen(),
          AppRoutes.adminUsers: (context) => const AdminUsersScreen(),
          AppRoutes.adminListings: (context) => const AdminListingsScreen(),
        },
      ),
    );
  }
}
