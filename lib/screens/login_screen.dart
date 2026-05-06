import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    final appState = Provider.of<AppState>(
      context,
      listen: false,
    );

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

    // 🔥 CUSTOM ERROR MESSAGE
    if (result != null) {
      String customError = "Something went wrong";

      if (result.contains('wrong-password') ||
          result.contains('invalid-credential')) {
        customError = "Wrong password";
      } else if (result.contains('user-not-found')) {
        customError = "User not found";
      } else if (result.contains('email-already-in-use')) {
        customError = "Email already registered";
      } else if (result.contains('weak-password')) {
        customError = "Password too weak";
      } else if (result.contains('invalid-email')) {
        customError = "Invalid email";
      }

      setState(() {
        error = customError;
      });

      return;
    }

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

  // 🔥 FORGOT PASSWORD
  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        error = "Enter your email first";
      });
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password reset email sent",
          ),
        ),
      );
    } catch (e) {
      setState(() {
        error = "Failed to send reset email";
      });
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
          MaterialPageRoute(
            builder: (_) => nextScreen,
          ),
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
              mainAxisAlignment:
                  MainAxisAlignment.center,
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
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [

                      // 🔥 EMAIL
                      TextField(
                        controller: emailController,
                        keyboardType:
                            TextInputType.emailAddress,
                        decoration:
                            const InputDecoration(
                          labelText: "Email",
                          prefixIcon:
                              Icon(Icons.email),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 🔥 PASSWORD
                      TextField(
                        controller:
                            passwordController,
                        obscureText: true,
                        decoration:
                            const InputDecoration(
                          labelText: "Password",
                          prefixIcon:
                              Icon(Icons.lock),
                        ),
                      ),

                      // 🔥 FORGOT PASSWORD
                      if (isLogin)
                        Align(
                          alignment:
                              Alignment.centerRight,
                          child: TextButton(
                            onPressed: resetPassword,
                            child: const Text(
                              "Forgot Password?",
                            ),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // 🔥 LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              isLoading
                                  ? null
                                  : submit,
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.orange,
                            padding:
                                const EdgeInsets.all(
                              15,
                            ),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color:
                                      Colors.white,
                                )
                              : Text(
                                  isLogin
                                      ? "Login"
                                      : "Register",
                                  style:
                                      const TextStyle(
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 🔥 SWITCH LOGIN/REGISTER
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

                      // 🔥 ERROR MESSAGE
                      if (error != null &&
                          error!.isNotEmpty)
                        Padding(
                          padding:
                              const EdgeInsets.only(
                            top: 10,
                          ),
                          child: Text(
                            error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                            textAlign:
                                TextAlign.center,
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