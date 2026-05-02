import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

// 🔥 IMPORT ALL SCREENS
import 'menu_screen.dart';
import 'admin/admin_dashboard.dart';
import 'vendor/screens/vendor_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  String? error;
  bool isLoading = false;

  Future<void> submit() async {
    final appState = Provider.of<AppState>(context, listen: false);

    setState(() {
      isLoading = true;
      error = null;
    });

    String? result;

    if (isLogin) {
      result = await appState.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
    } else {
      result = await appState.register(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (result != null) {
      setState(() {
        error = result;
      });
    } else {
      // ✅ ROLE-BASED NAVIGATION
      final role = appState.role;

      Widget nextScreen;

      if (role == 'admin') {
        nextScreen = const AdminDashboard();
      } else if (role == 'vendor') {
        nextScreen = const VendorDashboard();
      } else {
        nextScreen = const MenuScreen();
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    // 🔥 AUTO REDIRECT BASED ON ROLE
    if (appState.isLoggedIn) {
      Future.microtask(() {
        final role = appState.role;

        Widget nextScreen;

        if (role == 'admin') {
          nextScreen = const AdminDashboard();
        } else if (role == 'vendor') {
          nextScreen = const VendorDashboard();
        } else {
          nextScreen = const MenuScreen();
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => nextScreen),
        );
      });
    }

    return Scaffold(
      backgroundColor: Colors.green,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "NearBite 🥗",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Password",
                          prefixIcon: Icon(Icons.lock),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.all(15),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  isLogin ? "Login" : "Register",
                                  style: const TextStyle(fontSize: 16),
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: () {
                          setState(() {
                            isLogin = !isLogin;
                            error = null;
                          });
                        },
                        child: Text(
                          isLogin
                              ? "Don't have account? Register"
                              : "Already have account? Login",
                        ),
                      ),

                      if (error != null && error!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}