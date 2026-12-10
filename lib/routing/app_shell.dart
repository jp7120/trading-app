import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/money_formatter.dart';
import '../data/repositories/trading_repository.dart';
import '../features/holdings/holdings_screen.dart';
import '../features/market/market_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/watchlist/watchlists_screen.dart';

class TradingShell extends StatefulWidget {
  const TradingShell({super.key, required this.store});
  final TradingRepository store;

  @override
  State<TradingShell> createState() => _TradingShellState();
}

class _TradingShellState extends State<TradingShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      MarketScreen(store: widget.store),
      WatchlistsScreen(store: widget.store),
      HoldingsScreen(store: widget.store),
      OrdersScreen(store: widget.store),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF087F73),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.show_chart_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '021 TRADE',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                Text(
                  'PAPER MARKETS',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.5,
                    color: appMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: widget.store,
            builder: (context, _) => Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE9F4F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                formatRupees(widget.store.balancePaise),
                style: const TextStyle(
                  color: appGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            label: 'Watchlists',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Holdings',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
