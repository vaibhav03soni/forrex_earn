import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
  double _balance;
  final List<Map<String, dynamic>> _holdings;
  final List<String> _watchlist;

  // ===== GETTERS =====
  double get balance => _balance;

  List<Map<String, dynamic>> get holdings =>
      List.unmodifiable(_holdings);

  List<String> get watchlist =>
      List.unmodifiable(_watchlist);

  // ===== CONSTRUCTOR =====
  UserProvider({
    double balance = 0.0,
    List<Map<String, dynamic>> holdings = const [],
    List<String> watchlist = const [],
  })  : _balance = balance,
        _holdings = List.from(holdings),
        _watchlist = List.from(watchlist);

  // ===== MOCK DATA (REALISTIC DEMO USER) =====
  factory UserProvider.mock() {
    return UserProvider(
      balance: 100000, // ₹1 Lakh demo wallet
      holdings: [
        {
          'symbol': 'RELIANCE',
          'qty': 10.0,
          'avgPrice': 2400.0,
        },
        {
          'symbol': 'TCS',
          'qty': 5.0,
          'avgPrice': 3500.0,
        },
        {
          'symbol': 'BTC',
          'qty': 0.02,
          'avgPrice': 4500000.0,
        },
      ],
      watchlist: [
        'RELIANCE',
        'TCS',
        'HDFCBANK',
        'INFY',
        'BTC',
        'ETH',
      ],
    );
  }

  // ===== BALANCE METHODS =====
  void credit(double amount) {
    if (amount <= 0) return;
    _balance += amount;
    notifyListeners();
  }

  void debit(double amount) {
    if (amount <= 0 || amount > _balance) return;
    _balance -= amount;
    notifyListeners();
  }

  void setBalance(double newBalance) {
    if (newBalance < 0) return;
    _balance = newBalance;
    notifyListeners();
  }

  // ===== HOLDINGS METHODS =====
  Map<String, dynamic>? getHolding(String symbol) {
    try {
      return _holdings.firstWhere(
        (h) => h['symbol'] == symbol.toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  void buy(String symbol, double qty, double price) {
    if (qty <= 0 || price <= 0) return;

    final sym = symbol.toUpperCase();
    final cost = qty * price;

    if (cost > _balance) return;

    final existing = getHolding(sym);

    if (existing != null) {
      final oldQty = existing['qty'];
      final oldAvg = existing['avgPrice'];

      final newQty = oldQty + qty;
      final newAvg =
          ((oldQty * oldAvg) + (qty * price)) / newQty;

      existing['qty'] = newQty;
      existing['avgPrice'] = newAvg;
    } else {
      _holdings.add({
        'symbol': sym,
        'qty': qty,
        'avgPrice': price,
      });
    }

    _balance -= cost;
    notifyListeners();
  }

  void sell(String symbol, double qty, double price) {
    if (qty <= 0 || price <= 0) return;

    final sym = symbol.toUpperCase();
    final existing = getHolding(sym);

    if (existing == null) return;

    final oldQty = existing['qty'];

    if (qty > oldQty) return;

    existing['qty'] = oldQty - qty;

    if (existing['qty'] <= 0) {
      _holdings.removeWhere((h) => h['symbol'] == sym);
    }

    _balance += qty * price;
    notifyListeners();
  }

  // ===== WATCHLIST METHODS =====
  void addToWatchlist(String symbol) {
    final sym = symbol.trim().toUpperCase();
    if (sym.isEmpty) return;

    if (!_watchlist.contains(sym)) {
      _watchlist.add(sym);
      notifyListeners();
    }
  }

  void removeFromWatchlist(String symbol) {
    _watchlist.remove(symbol.toUpperCase());
    notifyListeners();
  }

  bool isInWatchlist(String symbol) {
    return _watchlist.contains(symbol.toUpperCase());
  }

  // ===== PORTFOLIO HELPERS =====
  double portfolioValue(Map<String, double> livePrices) {
    double total = 0;

    for (final h in _holdings) {
      final symbol = h['symbol'];
      final qty = h['qty'];

      final live = livePrices[symbol] ?? 0;
      total += qty * live;
    }

    return total;
  }

  double investedValue() {
    double total = 0;

    for (final h in _holdings) {
      total += h['qty'] * h['avgPrice'];
    }

    return total;
  }

  void clearAll() {
    _balance = 0;
    _holdings.clear();
    _watchlist.clear();
    notifyListeners();
  }
}
