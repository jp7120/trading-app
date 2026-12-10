import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/trade_order.dart';
import '../../data/repositories/trading_repository.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.store});
  final TradingRepository store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => store.orders.isEmpty
        ? const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message:
                'Your simulated trades and execution prices will show up here.',
          )
        : ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
            children: [
              const Text('ACTIVITY', style: eyebrowTextStyle),
              const SizedBox(height: 8),
              const Text(
                'Order history',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: appInk,
                ),
              ),
              const SizedBox(height: 16),
              for (final order in store.orders) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: order.side == TradeSide.buy
                          ? const Color(0xFFE5F4EE)
                          : const Color(0xFFFFECEC),
                      child: Icon(
                        order.side == TradeSide.buy
                            ? Icons.south_west
                            : Icons.north_east,
                        size: 18,
                        color: order.side == TradeSide.buy ? appGreen : appRed,
                      ),
                    ),
                    title: Text(
                      '${order.side.name.toUpperCase()}  ${order.symbol}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${order.quantity} shares · ${formatDate(order.createdAt)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatRupees(order.valuePaise),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: appInk,
                          ),
                        ),
                        Text(
                          '@ ${formatRupees(order.pricePaise)}',
                          style: const TextStyle(fontSize: 10, color: appMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
  );
}

String formatDate(DateTime date) {
  final local = date.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final suffix = local.hour < 12 ? 'AM' : 'PM';
  return '${local.day}/${local.month}/${local.year} · $hour:$minute $suffix';
}
