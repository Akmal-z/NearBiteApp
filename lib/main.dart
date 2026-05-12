import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'firebase_options.dart';

// Providers
import 'providers/app_state.dart';
import 'providers/network_provider.dart';

// 🔥 SERVICES
import 'services/notification_service.dart';

// 🔥 VENDOR
import 'screens/vendor/providers/vendor_provider.dart';
import 'screens/vendor/screens/vendor_dashboard.dart';

// 🔥 SCREENS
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

  try {
    // 🔥 FIREBASE INIT
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print("✅ Firebase initialized");

    // 🔥 FIRESTORE OFFLINE CACHE FIX
    FirebaseFirestore.instance.settings =
        const Settings(
      persistenceEnabled: true,
    );

    print("✅ Firestore cache enabled");

    // 🔥 HIVE
    await Hive.initFlutter();

    print("✅ Hive initialized");

    // 🔔 NOTIFICATIONS
    await NotificationService.init();

    print("✅ Notifications initialized");

    // 💳 STRIPE
    Stripe.publishableKey =
        "pk_test_51TLlhEKI4AiD5aKrl8YyWlTG3zKU5PLbCfanPHdRuFhSDOb9GIf6hUvqtYy3F9k1Xdd3cQGQ9SFRIUg2fBvP1p5x00pep5E6jR";

    print("✅ Stripe initialized");
  } catch (e) {
    print("❌ INIT ERROR: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 🔥 APP STATE
        ChangeNotifierProvider(
          create: (_) => AppState(),
        ),

        // 🔥 VENDOR
        ChangeNotifierProvider(
          create: (_) => VendorProvider(),
        ),

        // 🔥 NETWORK
        ChangeNotifierProvider(
          create: (_) => NetworkProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // 🎨 THEME
        theme: ThemeData(
          primaryColor: const Color(0xFF4CAF50),
          scaffoldBackgroundColor:
              const Color(0xFFF5F5F5),
          fontFamily: 'Roboto',

          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF4CAF50),
            elevation: 0,
          ),

          elevatedButtonTheme:
              ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding:
                  const EdgeInsets.symmetric(
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // 🔗 ROUTES
        routes: {
          '/menu': (context) =>
              const MenuScreen(),

          '/cart': (context) =>
              const CartScreen(),

          '/orders': (context) =>
              const OrderScreen(),

          '/payment': (context) =>
              const PaymentScreen(),

          '/success': (context) =>
              const PaymentSuccessScreen(),
        },

        // 🔥 HOME
        home:
            Consumer2<AppState, NetworkProvider>(
          builder:
              (context, appState, network, _) {
            Widget currentScreen;

            // ❌ NOT LOGIN
            if (!appState.isLoggedIn) {
              currentScreen =
                  const LoginScreen();
            }

            // 🔥 ADMIN
            else if (appState.role ==
                'admin') {
              currentScreen =
                  const AdminDashboard();
            }

            // 🔥 VENDOR
            else if (appState.role ==
                'vendor') {
              currentScreen =
                  const VendorDashboard();
            }

            // 👤 USER
            else {
              currentScreen =
                  const MenuScreen();
            }

            return Stack(
              children: [
                currentScreen,

                // 🔥 OFFLINE BANNER
                if (!network.isOnline)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Material(
                      color: Colors.red,
                      elevation: 10,
                      child: SafeArea(
                        bottom: false,
                        child: Container(
                          width:
                              double.infinity,
                          padding:
                              const EdgeInsets.all(
                            10,
                          ),
                          child: const Text(
                            "Offline Mode - Some features unavailable",
                            textAlign:
                                TextAlign.center,
                            style: TextStyle(
                              color:
                                  Colors.white,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}