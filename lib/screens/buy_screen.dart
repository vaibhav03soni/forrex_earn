import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  double amount = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final coin = ModalRoute.of(context)!.settings.arguments as Map;

    final price = coin['current_price'];
    final units = amount / price;

    return Scaffold(
      appBar: AppBar(title: Text("Buy ${coin['symbol']}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Price: ₹$price"),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
              onChanged: (v) => setState(() => amount = double.tryParse(v) ?? 0),
            ),
            Text("Units: $units"),
            ElevatedButton(
              onPressed: amount > 0 && amount <= user.balance
                  ? () {
                      user.buy(coin['symbol'], units, price);
                      Navigator.pop(context);
                    }
                  : null,
              child: const Text("BUY"),
            ),
          ],
        ),
      ),
    );
  }
}
