import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class NeftScreen extends StatefulWidget {
  const NeftScreen({super.key});

  @override
  State<NeftScreen> createState() => _NeftScreenState();
}

class _NeftScreenState extends State<NeftScreen> {
  final TextEditingController amountCtrl = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  void _sendMoney(UserProvider user) async {
    final text = amountCtrl.text.trim();

    if (text.isEmpty) {
      _showMessage("Please enter amount");
      return;
    }

    final amt = double.tryParse(text);

    if (amt == null || amt <= 0) {
      _showMessage("Enter valid amount");
      return;
    }

    if (amt > user.balance) {
      _showMessage("Insufficient balance");
      return;
    }

    setState(() => isLoading = true);

    // simulate bank processing delay
    await Future.delayed(const Duration(seconds: 2));

    user.deduct(amt);

    setState(() => isLoading = false);

    _showSuccessDialog(amt);
    amountCtrl.clear();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _showSuccessDialog(double amt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text("Transfer Successful"),
        content: Text("₹ ${amt.toStringAsFixed(2)} sent via NEFT"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          "NEFT Transfer",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== ACCOUNT BALANCE CARD =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Available Balance",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "₹ ${user.balance.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ===== AMOUNT LABEL =====
            const Text(
              "Transfer Amount",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            // ===== AMOUNT INPUT =====
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                prefixText: "₹ ",
                hintText: "Enter amount",
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ===== SEND BUTTON =====
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isLoading ? null : () => _sendMoney(user),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "SEND MONEY",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== INFO TEXT =====
            Text(
              "NEFT transfers are processed as per RBI banking schedule.",
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
