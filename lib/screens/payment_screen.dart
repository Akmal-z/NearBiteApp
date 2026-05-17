import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'payment_success.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "Cash on Delivery";

  bool isLoading = false;

  // ==========================================
  // 🔥 PAYMENT PROCESS
  // ==========================================
  Future<void> processPayment(BuildContext context) async {
    final appState = Provider.of<AppState>(context, listen: false);

    setState(() {
      isLoading = true;
    });

    bool paymentSuccess = false;

    try {
      // ==========================================
      // 💳 STRIPE PAYMENT
      // ==========================================
      if (selectedMethod == "Card (Stripe)") {
        paymentSuccess = await makeStripePayment();
      }

      // ==========================================
      // 🏦 FPX PAYMENT
      // ==========================================
      else if (selectedMethod == "FPX Online Banking") {
        paymentSuccess = await makeFPXPayment();
      }

      // ==========================================
      // 💚 TOUCH N GO PAYMENT
      // ==========================================
      else if (selectedMethod == "Touch 'n Go eWallet") {
        paymentSuccess = await makeTngPayment();
      }

      // ==========================================
      // 🚚 CASH ON DELIVERY
      // ==========================================
      else if (selectedMethod == "Cash on Delivery") {
        paymentSuccess = await placeCashOnDeliveryOrder();
      }

      // ==========================================
      // ✅ PAYMENT SUCCESS
      // ==========================================
      if (paymentSuccess && mounted) {
        // Confirm order
        appState.confirmOrder();

        // Go success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const PaymentSuccessScreen(),
          ),
        );
      }

      // ==========================================
      // ❌ PAYMENT FAILED
      // ==========================================
      else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Payment Failed"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ==========================================
  // 💳 STRIPE
  // ==========================================
  Future<bool> makeStripePayment() async {
    await Future.delayed(const Duration(seconds: 2));

    // TODO:
    // Add real Stripe payment here

    return true;
  }

  // ==========================================
  // 🏦 FPX
  // ==========================================
  Future<bool> makeFPXPayment() async {
    await Future.delayed(const Duration(seconds: 2));

    // TODO:
    // Add FPX logic here

    return true;
  }

  // ==========================================
  // 💚 TOUCH N GO
  // ==========================================
  Future<bool> makeTngPayment() async {
    await Future.delayed(const Duration(seconds: 2));

    // TODO:
    // Add TNG logic here

    return true;
  }

  // ==========================================
  // 🚚 CASH ON DELIVERY
  // ==========================================
  Future<bool> placeCashOnDeliveryOrder() async {
    await Future.delayed(const Duration(seconds: 1));

    // TODO:
    // Save order to Firebase here

    return true;
  }

  // ==========================================
  // 🔥 PAYMENT OPTION WIDGET
  // ==========================================
  Widget buildPaymentOption(String title) {
    return RadioListTile<String>(
      title: Text(title),
      value: title,
      groupValue: selectedMethod,
      onChanged: (value) {
        setState(() {
          selectedMethod = value!;
        });
      },
    );
  }

  // ==========================================
  // 🔥 UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment 💳"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Select Payment Method",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // 💳 PAYMENT OPTIONS
            buildPaymentOption("Card (Stripe)"),
            buildPaymentOption("FPX Online Banking"),
            buildPaymentOption("Touch 'n Go eWallet"),
            buildPaymentOption("Cash on Delivery"),

            const SizedBox(height: 20),

            // 💰 TOTAL
            Text(
              "Total: RM ${appState.total.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacer(),

            // 🔥 PAY BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () => processPayment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(15),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text("Pay with $selectedMethod"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}