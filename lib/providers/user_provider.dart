import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  double balance = 100000;
  List<String> watchlist = ['BTC', 'ETH'];
  List<Map<String, dynamic>> holdings = [];

  void buy(String symbol, double qty, double price) {
    balance -= qty * price;
    holdings.add({
      'symbol': symbol,
      'qty': qty,
      'price': price,
    });
    notifyListeners();
  }

  void addToWatchlist(String symbol) {
    if (!watchlist.contains(symbol)) {
      watchlist.add(symbol);
      notifyListeners();
    }
  }

  void deduct(double amount) {
    balance -= amount;
    notifyListeners();
  }
}
