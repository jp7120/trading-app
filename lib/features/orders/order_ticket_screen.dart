import 'package:flutter/material.dart';

import '../../core/constants/instruments.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/live_quote_widgets.dart';
import '../../data/models/trade_order.dart';
import '../../data/repositories/trading_repository.dart';

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.store, required this.symbol});
  final TradingRepository store;
  final String symbol;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final _quantityController = TextEditingController(text: '1');
  TradeSide _side = TradeSide.buy;
  String? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final instrument = instruments.firstWhere(
      (item) => item.symbol == widget.symbol,
    );
    final quantity = int.tryParse(_quantityController.text) ?? 0;
    final holding = widget.store.holdings[widget.symbol];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order ticket',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            color: appInk,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: QuotePulse(
                quote: widget.store.market.quotes[widget.symbol]!,
                builder: (context, quote, flash) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  color: flash,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        instrument.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          letterSpacing: 1,
                          color: Color(0xFFA8C4D0),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        instrument.symbol,
                        style: const TextStyle(
                          fontSize: 23,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupees(quote.pricePaise),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Text(
                            '${quote.changePaise >= 0 ? '+' : ''}${formatRupees(quote.changePaise)} (${quote.changePercent >= 0 ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%)',
                            style: TextStyle(
                              color: quote.changePaise >= 0
                                  ? const Color(0xFF69D5AC)
                                  : const Color(0xFFFF9398),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text('ORDER SIDE', style: eyebrowTextStyle),
          const SizedBox(height: 8),
          SegmentedButton<TradeSide>(
            segments: const [
              ButtonSegment(
                value: TradeSide.buy,
                label: Text('Buy'),
                icon: Icon(Icons.add_circle_outline),
              ),
              ButtonSegment(
                value: TradeSide.sell,
                label: Text('Sell'),
                icon: Icon(Icons.remove_circle_outline),
              ),
            ],
            selected: {_side},
            onSelectionChanged: (selection) => setState(() {
              _side = selection.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 20),
          const Text('QUANTITY', style: eyebrowTextStyle),
          const SizedBox(height: 8),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter whole shares',
              suffixText: 'shares',
              errorText: _error,
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_side == TradeSide.sell)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                'Available to sell: ${holding?.quantity ?? 0} shares',
                style: const TextStyle(color: appMuted, fontSize: 12),
              ),
            ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: QuotePulse(
                quote: widget.store.market.quotes[widget.symbol]!,
                builder: (context, quote, _) {
                  final total = quantity > 0 ? quote.pricePaise * quantity : 0;
                  return Column(
                    children: [
                      KeyValue(
                        label: 'Market price',
                        value: formatRupees(quote.pricePaise),
                      ),
                      const SizedBox(height: 12),
                      KeyValue(
                        label: 'Estimated order value',
                        value: formatRupees(total),
                        strong: true,
                      ),
                      const SizedBox(height: 12),
                      KeyValue(
                        label: 'Available balance',
                        value: formatRupees(widget.store.balancePaise),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submitting ? null : () => _submit(quantity),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    '${_side == TradeSide.buy ? 'Buy' : 'Sell'} ${instrument.symbol}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Simulated market order · executes at the latest mock price',
            textAlign: TextAlign.center,
            style: TextStyle(color: appMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(int quantity) async {
    if (quantity <= 0) {
      setState(
        () => _error = 'Enter a whole-share quantity greater than zero.',
      );
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.store.placeOrder(
        symbol: widget.symbol,
        side: _side,
        quantity: quantity,
      );
      if (!mounted) return;
      final order = widget.store.orders.first;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ConfirmationScreen(order: order),
        ),
      );
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ArgumentError catch (error) {
      if (mounted) setState(() => _error = error.message?.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.order});
  final TradeOrder order;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Order confirmed')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFE5F4EE),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded, size: 42, color: appGreen),
          ),
          const SizedBox(height: 18),
          const Text(
            'Order placed',
            style: TextStyle(
              fontSize: 25,
              color: appInk,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${order.side.name.toUpperCase()} ${order.quantity} ${order.symbol} shares',
            style: const TextStyle(color: appMuted),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                children: [
                  KeyValue(
                    label: 'Executed price',
                    value: formatRupees(order.pricePaise),
                  ),
                  const SizedBox(height: 13),
                  KeyValue(
                    label: 'Order value',
                    value: formatRupees(order.valuePaise),
                    strong: true,
                  ),
                  const SizedBox(height: 13),
                  KeyValue(label: 'Order ID', value: order.id),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('Back to dashboard'),
          ),
        ],
      ),
    ),
  );
}

Future<void> openTicket(
  BuildContext context,
  TradingRepository store,
  String symbol,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => TicketScreen(store: store, symbol: symbol),
  ),
);
