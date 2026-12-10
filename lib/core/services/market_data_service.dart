import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/models/quote.dart';
import '../constants/instruments.dart';

class MarketDataService {
  MarketDataService({
    Random? random,
    this.tickInterval = const Duration(milliseconds: 150),
  }) : _random = random ?? Random() {
    for (final instrument in instruments) {
      quotes[instrument.symbol] = ValueNotifier(
        Quote(
          pricePaise: instrument.startingPricePaise,
          previousClosePaise: instrument.startingPricePaise,
          isUp: true,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  final Duration tickInterval;
  final Random _random;
  final Map<String, ValueNotifier<Quote>> quotes = {};
  Timer? _timer;
  int _nextInstrument = 0;

  void start() {
    _timer ??= Timer.periodic(tickInterval, (_) => tick());
  }

  void tick() {
    final instrument = instruments[_nextInstrument];
    _nextInstrument = (_nextInstrument + 1) % instruments.length;
    final notifier = quotes[instrument.symbol]!;
    final oldQuote = notifier.value;
    final movement = _random.nextInt(31) + 1;
    final up = _random.nextBool();
    final price = max(1, oldQuote.pricePaise + (up ? movement : -movement));
    notifier.value = Quote(
      pricePaise: price,
      previousClosePaise: oldQuote.previousClosePaise,
      isUp: up,
      updatedAt: DateTime.now(),
    );
  }

  void dispose() {
    _timer?.cancel();
    for (final quote in quotes.values) {
      quote.dispose();
    }
  }
}
