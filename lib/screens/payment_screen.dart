import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'order_screen.dart';
import 'payment_success.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "Cash on Delivery";

  void processPayment(BuildContext context) async {
    final appState = Provider.of<AppState>(context, listen: false);

    // 🔄 Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(const Duration(seconds: 2));

    Navigator.pop(context); // close loading

    // ✅ Confirm order
    appState.confirmOrder();

    // ✅ Go to SUCCESS screen (NEW FLOW)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const PaymentSuccessScreen(),
      ),
    );
  }

  Widget buildPaymentOption(String title) {
    return RadioListTile(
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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // 💳 Payment Options
            buildPaymentOption("Card (Stripe)"),
            buildPaymentOption("FPX Online Banking"),
            buildPaymentOption("Touch 'n Go eWallet"),
            buildPaymentOption("Cash on Delivery"),

            const SizedBox(height: 20),

            // 💰 Total
            Text(
              "Total: RM ${appState.total.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacer(),

            // 🔥 Pay Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => processPayment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(15),
                ),
                child: Text("Pay with $selectedMethod"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}