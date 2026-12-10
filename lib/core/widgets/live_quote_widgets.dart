import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/instruments.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';
import '../../data/models/quote.dart';
import '../../data/repositories/trading_repository.dart';

class InstrumentRow extends StatelessWidget {
  const InstrumentRow({
    super.key,
    required this.store,
    required this.symbol,
    required this.onTap,
    required this.trailing,
  });
  final TradingRepository store;
  final String symbol;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final instrument = instruments.firstWhere((item) => item.symbol == symbol);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
        child: QuotePulse(
          quote: store.market.quotes[symbol]!,
          builder: (context, quote, flash) => AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            color: flash,
            child: Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2F3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    symbol.substring(0, 1),
                    style: const TextStyle(
                      color: Color(0xFF087F73),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        symbol,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: appInk,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        instrument.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: appMuted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupees(quote.pricePaise),
                      style: const TextStyle(
                        fontSize: 13,
                        color: appInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${quote.changePaise >= 0 ? '+' : ''}${formatRupees(quote.changePaise)}  ${quote.changePercent >= 0 ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 10,
                        color: quote.changePaise >= 0 ? appGreen : appRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 7),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuotePulse extends StatefulWidget {
  const QuotePulse({super.key, required this.quote, required this.builder});
  final ValueListenable<Quote> quote;
  final Widget Function(BuildContext, Quote, Color) builder;

  @override
  State<QuotePulse> createState() => _QuotePulseState();
}

class _QuotePulseState extends State<QuotePulse> {
  Timer? _timer;
  Color _flash = Colors.transparent;

  @override
  void initState() {
    super.initState();
    widget.quote.addListener(_onQuote);
  }

  @override
  void didUpdateWidget(covariant QuotePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quote != widget.quote) {
      oldWidget.quote.removeListener(_onQuote);
      widget.quote.addListener(_onQuote);
    }
  }

  void _onQuote() {
    _timer?.cancel();
    setState(
      () => _flash = widget.quote.value.isUp
          ? const Color(0x1C168A66)
          : const Color(0x1CD04B53),
    );
    _timer = Timer(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _flash = Colors.transparent);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.quote.removeListener(_onQuote);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.quote.value, _flash);
}
