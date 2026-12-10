import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradeing_app/core/utils/money_formatter.dart';
import 'package:tradeing_app/data/models/trade_order.dart';
import 'package:tradeing_app/data/repositories/trading_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'executes trades at the current paise price and restores state',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final store = await TradingRepository.load(startFeed: false);

      await store.placeOrder(
        symbol: 'RELIANCE',
        side: TradeSide.buy,
        quantity: 2,
      );
      final executed = store.orders.first;
      expect(executed.pricePaise, 292450);
      expect(executed.valuePaise, 584900);
      expect(
        store.balancePaise,
        TradingRepository.initialBalancePaise - 584900,
      );
      expect(store.holdings['RELIANCE']!.quantity, 2);

      await expectLater(
        store.placeOrder(symbol: 'RELIANCE', side: TradeSide.sell, quantity: 3),
        throwsA(isA<StateError>()),
      );
      await store.placeOrder(
        symbol: 'RELIANCE',
        side: TradeSide.sell,
        quantity: 2,
      );
      expect(store.holdings, isEmpty);

      await store.createWatchlist('Long term');
      final restored = await TradingRepository.load(startFeed: false);
      expect(
        restored.watchlists.map((list) => list.name),
        contains('Long term'),
      );
      expect(restored.orders, hasLength(2));
      expect(
        restored.balancePaise,
        TradingRepository.initialBalancePaise - 584900,
      );

      for (final list in restored.watchlists.toList()) {
        await restored.deleteWatchlist(list.id);
      }
      expect(restored.watchlists, isEmpty);
      final emptyRestore = await TradingRepository.load(startFeed: false);
      expect(emptyRestore.watchlists, isEmpty);

      store.dispose();
      restored.dispose();
      emptyRestore.dispose();
      expect(formatRupees(123456), '₹1,234.56');
      expect(preferences.getString('trading_app_state_v1'), isNotNull);
    },
  );

  test(
    'rejects zero or negative quantities without changing the wallet',
    () async {
      final store = await TradingRepository.load(startFeed: false);
      for (final quantity in [0, -1]) {
        await expectLater(
          store.placeOrder(
            symbol: 'TCS',
            side: TradeSide.buy,
            quantity: quantity,
          ),
          throwsA(isA<ArgumentError>()),
        );
      }
      await expectLater(
        store.placeOrder(
          symbol: 'RELIANCE',
          side: TradeSide.buy,
          quantity: 400,
        ),
        throwsA(isA<StateError>()),
      );
      expect(store.balancePaise, TradingRepository.initialBalancePaise);
      expect(store.orders, isEmpty);
      store.dispose();
    },
  );

  test('persists watchlist order and stock membership', () async {
    final store = await TradingRepository.load(startFeed: false);
    final primary = store.watchlists.single;
    await store.reorderWatchlist(primary.id, 0, 3);
    expect(primary.symbols, ['TCS', 'INFY', 'HDFCBANK', 'RELIANCE']);
    await store.removeFromWatchlist(primary.id, 'TCS');

    await store.createWatchlist('Second list');
    final secondary = store.watchlists.last;
    await store.addToWatchlist(secondary.id, 'TCS');

    final restored = await TradingRepository.load(startFeed: false);
    expect(restored.watchlists.first.symbols, ['INFY', 'HDFCBANK', 'RELIANCE']);
    expect(restored.watchlists.last.symbols, ['TCS']);
    store.dispose();
    restored.dispose();
  });
}
