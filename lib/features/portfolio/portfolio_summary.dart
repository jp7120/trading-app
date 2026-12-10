import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/money_formatter.dart';

class PortfolioSummary extends StatelessWidget {
  const PortfolioSummary({
    super.key,
    required this.invested,
    required this.current,
    required this.pnl,
    required this.pnlPercent,
  });
  final int invested;
  final int current;
  final int pnl;
  final double pnlPercent;

  @override
  Widget build(BuildContext context) => Card(
    color: appInk,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL P&L',
            style: TextStyle(
              color: Color(0xFFA8C4D0),
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${formatSignedRupees(pnl)}  (${pnlPercent >= 0 ? '+' : ''}${pnlPercent.toStringAsFixed(2)}%)',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: pnl >= 0
                  ? const Color(0xFF69D5AC)
                  : const Color(0xFFFF9398),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _SummaryNumber(label: 'INVESTED', value: formatRupees(invested)),
              const Spacer(),
              _SummaryNumber(
                label: 'CURRENT VALUE',
                value: formatRupees(current),
                alignEnd: true,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _SummaryNumber extends StatelessWidget {
  const _SummaryNumber({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });
  final String label;
  final String value;
  final bool alignEnd;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Color(0xFFA8C4D0),
          fontSize: 9,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
