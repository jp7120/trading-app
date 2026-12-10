import 'package:flutter/material.dart';

import '../../core/constants/instruments.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/live_quote_widgets.dart';
import '../../data/repositories/trading_repository.dart';
import '../orders/order_ticket_screen.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key, required this.store});
  final TradingRepository store;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
    children: [
      const Text('MARKET OVERVIEW', style: eyebrowTextStyle),
      const SizedBox(height: 7),
      const Text(
        'Your market, live.',
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: appInk,
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'Mock NSE feed · prices update continuously',
        style: TextStyle(color: appMuted, fontSize: 13),
      ),
      const SizedBox(height: 20),
      _MarketPulseCard(store: store),
      const SizedBox(height: 20),
      SectionHeading(title: 'ACTIVE STOCKS', trailing: '10 instruments'),
      const SizedBox(height: 10),
      Card(
        child: Column(
          children: [
            for (var index = 0; index < instruments.length; index++) ...[
              InstrumentRow(
                store: store,
                symbol: instruments[index].symbol,
                onTap: () =>
                    openTicket(context, store, instruments[index].symbol),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: appMuted,
                  size: 20,
                ),
              ),
              if (index != instruments.length - 1) const Hairline(),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Tap any stock to open its order ticket.',
        textAlign: TextAlign.center,
        style: TextStyle(color: appMuted, fontSize: 12),
      ),
    ],
  );
}

class _MarketPulseCard extends StatelessWidget {
  const _MarketPulseCard({required this.store});
  final TradingRepository store;

  @override
  Widget build(BuildContext context) => Card(
    color: appInk,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PAPER TRADING',
                  style: TextStyle(
                    color: Color(0xFFA8C4D0),
                    fontSize: 10,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Practice with live\nmock prices.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 9),
                Row(
                  children: [
                    _LiveDot(),
                    SizedBox(width: 6),
                    Text(
                      'FEED CONNECTED',
                      style: TextStyle(
                        color: Color(0xFF91DCC4),
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'YOUR BALANCE',
                  style: TextStyle(
                    color: Color(0xFFA8C4D0),
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: store,
                  builder: (context, _) => Text(
                    formatRupees(store.balancePaise),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Available to invest',
                  style: TextStyle(color: Color(0xFFA8C4D0), fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _LiveDot extends StatelessWidget {
  const _LiveDot();
  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: const BoxDecoration(
      color: Color(0xFF4CCB9A),
      shape: BoxShape.circle,
    ),
  );
}
