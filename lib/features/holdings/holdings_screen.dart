import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/live_quote_widgets.dart';
import '../../data/models/holding.dart';
import '../../data/repositories/trading_repository.dart';
import '../orders/order_ticket_screen.dart';
import '../portfolio/portfolio_summary.dart';

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key, required this.store});
  final TradingRepository store;

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

enum _HoldingSort { pnl, symbol, value }

class _HoldingsScreenState extends State<HoldingsScreen> {
  _HoldingSort _sort = _HoldingSort.pnl;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: widget.store.portfolioRevision,
    builder: (context, revision, child) {
      final holdings = widget.store.holdings.values.toList();
      holdings.sort((a, b) {
        switch (_sort) {
          case _HoldingSort.pnl:
            final delta =
                _holdingPnl(widget.store, b) - _holdingPnl(widget.store, a);
            return delta != 0 ? delta : a.symbol.compareTo(b.symbol);
          case _HoldingSort.symbol:
            return a.symbol.compareTo(b.symbol);
          case _HoldingSort.value:
            return _holdingValue(widget.store, b) -
                _holdingValue(widget.store, a);
        }
      });
      var invested = 0;
      var current = 0;
      for (final holding in holdings) {
        invested += holding.averagePricePaise * holding.quantity;
        current +=
            widget.store.quote(holding.symbol).pricePaise * holding.quantity;
      }
      final pnl = current - invested;
      final pnlPercent = invested == 0 ? 0.0 : pnl * 100 / invested;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('YOUR PORTFOLIO', style: eyebrowTextStyle),
                const SizedBox(height: 8),
                const Text(
                  'Holdings',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: appInk,
                  ),
                ),
                const SizedBox(height: 14),
                PortfolioSummary(
                  invested: invested,
                  current: current,
                  pnl: pnl,
                  pnlPercent: pnlPercent,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('POSITIONS', style: eyebrowTextStyle),
                    const Spacer(),
                    const Text(
                      'Sort by ',
                      style: TextStyle(fontSize: 12, color: appMuted),
                    ),
                    DropdownButton<_HoldingSort>(
                      value: _sort,
                      underline: const SizedBox.shrink(),
                      isDense: true,
                      items: const [
                        DropdownMenuItem(
                          value: _HoldingSort.pnl,
                          child: Text('P&L'),
                        ),
                        DropdownMenuItem(
                          value: _HoldingSort.symbol,
                          child: Text('Symbol'),
                        ),
                        DropdownMenuItem(
                          value: _HoldingSort.value,
                          child: Text('Value'),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _sort = value ?? _HoldingSort.pnl),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: holdings.isEmpty
                ? const EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'No holdings yet',
                    message: 'Your positions will appear here after your first buy order.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    itemCount: holdings.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final holding = holdings[index];
                      return _HoldingTile(
                        store: widget.store,
                        holding: holding,
                        onTap: () =>
                            openTicket(context, widget.store, holding.symbol),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );
}

class _HoldingTile extends StatelessWidget {
  const _HoldingTile({
    required this.store,
    required this.holding,
    required this.onTap,
  });
  final TradingRepository store;
  final Holding holding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: QuotePulse(
          quote: store.market.quotes[holding.symbol]!,
          builder: (context, quote, flash) {
            final value = quote.pricePaise * holding.quantity;
            final invested = holding.averagePricePaise * holding.quantity;
            final pnl = value - invested;
            final percent = pnl * 100 / invested;
            final positive = pnl >= 0;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              color: flash,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          holding.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: appInk,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${holding.quantity} shares · Avg ${formatRupees(holding.averagePricePaise)}',
                          style: const TextStyle(fontSize: 11, color: appMuted),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'LTP ${formatRupees(quote.pricePaise)}',
                          style: const TextStyle(fontSize: 11, color: appMuted),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupees(value),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: appInk,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${formatSignedRupees(pnl)}  (${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(2)}%)',
                        style: TextStyle(
                          fontSize: 11,
                          color: positive ? appGreen : appRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: appMuted,
                    size: 20,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

int _holdingPnl(TradingRepository store, Holding holding) =>
    (store.quote(holding.symbol).pricePaise - holding.averagePricePaise) *
    holding.quantity;

int _holdingValue(TradingRepository store, Holding holding) =>
    store.quote(holding.symbol).pricePaise * holding.quantity;
