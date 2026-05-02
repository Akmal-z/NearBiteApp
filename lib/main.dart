import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import 'firebase_options.dart';
import 'providers/app_state.dart';

// 🔥 NOTIFICATION SERVICE
import 'services/notification_service.dart';

// 🔥 VENDOR
import 'screens/vendor/providers/vendor_provider.dart';
import 'screens/vendor/screens/vendor_dashboard.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/order_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/payment_success.dart';

// 🔥 ADMIN
import 'screens/admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Firebase Init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔔 Notifications
  await NotificationService.init();

  // 💳 Stripe
  Stripe.publishableKey =
      "pk_test_51TLlhEKI4AiD5aKrl8YyWlTG3zKU5PLbCfanPHdRuFhSDOb9GIf6hUvqtYy3F9k1Xdd3cQGQ9SFRIUg2fBvP1p5x00pep5E6jR";

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => VendorProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🎨 THEME
      theme: ThemeData(
        primaryColor: const Color(0xFF4CAF50),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        fontFamily: 'Roboto',

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4CAF50),
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      // 🔗 ROUTES (NO LOGIN HERE ❌)
      routes: {
        '/menu': (context) => const MenuScreen(),
        '/cart': (context) => const CartScreen(),
        '/orders': (context) => const OrderScreen(),
        '/payment': (context) => const PaymentScreen(),
        '/success': (context) => const PaymentSuccessScreen(),
      },

      // 🔥 MAIN CONTROL (VERY IMPORTANT)
      home: Consumer<AppState>(
        builder: (context, appState, _) {
          // ❌ Not logged in → show login
          if (!appState.isLoggedIn) {
            return const LoginScreen();
          }

          // 🔥 ADMIN
          if (appState.role == 'admin') {
            return const AdminDashboard();
          }

          // 🔥 VENDOR
          if (appState.role == 'vendor') {
            return const VendorDashboard();
          }

          // 👤 NORMAL USER
          return const MenuScreen();
        },
      ),
    );
  }
}