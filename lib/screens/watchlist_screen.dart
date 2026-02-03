import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/marketapiservice.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  final MarketApiService api = MarketApiService();
  late Future<List> _future;

  @override
  void initState() {
    super.initState();
    _future = api.getCrypto();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = api.getCrypto();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          "My Watchlist",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.indigo,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List>(
          future: _future,
          builder: (context, snapshot) {
            // ===== LOADING =====
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            // ===== ERROR =====
            if (snapshot.hasError) {
              return _ErrorView(onRetry: _refresh);
            }

            final data = snapshot.data ?? [];

            // ===== FILTER WATCHLIST =====
            final filtered = data.where((e) {
              final symbol = e['symbol'].toString().toUpperCase();
              return user.watchlist.contains(symbol);
            }).toList();

            // ===== EMPTY =====
            if (filtered.isEmpty) {
              return const _EmptyWatchlistView();
            }

            // ===== LIST =====
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final coin = filtered[i];
                return _WatchlistCard(
                  coin: coin,
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/buy',
                    arguments: coin,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

//
// ===== WATCHLIST CARD =====
//
class _WatchlistCard extends StatelessWidget {
  final Map coin;
  final VoidCallback onTap;

  const _WatchlistCard({
    required this.coin,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = coin['current_price'] ?? 0;
    final change = coin['price_change_percentage_24h'] ?? 0;

    final isUp = change >= 0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(.12),
              blurRadius: 10,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [
            // ===== COIN ICON =====
            CircleAvatar(
              backgroundColor: Colors.indigo.shade50,
              child: Text(
                coin['symbol'].toString().substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),

            const SizedBox(width: 14),

            // ===== NAME + SYMBOL =====
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin['name'] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coin['symbol'].toString().toUpperCase(),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // ===== PRICE + CHANGE =====
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "₹ ${price.toString()}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${change.toStringAsFixed(2)}%",
                  style: TextStyle(
                    color: isUp ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//
// ===== EMPTY VIEW =====
//
class _EmptyWatchlistView extends StatelessWidget {
  const _EmptyWatchlistView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "No items in Watchlist",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }
}

//
// ===== ERROR VIEW =====
//
class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Failed to load market data",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}
