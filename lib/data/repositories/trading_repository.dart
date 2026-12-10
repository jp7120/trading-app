import 'package:flutter/foundation.dart';

import '../../core/constants/instruments.dart';
import '../../core/services/market_data_service.dart';
import '../../core/services/storage_service.dart';
import '../models/holding.dart';
import '../models/quote.dart';
import '../models/trade_order.dart';
import '../models/watchlist.dart';

class TradingRepository extends ChangeNotifier {
  TradingRepository._(
    this._storage, {
    MarketDataService? market,
    bool startFeed = true,
  }) : market = market ?? MarketDataService() {
    if (startFeed) this.market.start();
    this.market.quotes.forEach((symbol, quote) {
      quote.addListener(() {
        if (holdings.containsKey(symbol)) {
          portfolioRevision.value++;
        }
      });
    });
  }

  static const initialBalancePaise = 100000000;

  final StorageService _storage;
  final MarketDataService market;
  final ValueNotifier<int> portfolioRevision = ValueNotifier(0);
  final List<Watchlist> watchlists = [];
  final Map<String, Holding> holdings = {};
  final List<TradeOrder> orders = [];
  int balancePaise = initialBalancePaise;

  static Future<TradingRepository> load({bool startFeed = true}) async {
    final storage = await StorageService.load();
    final store = TradingRepository._(storage, startFeed: false);
    final data = storage.readState();
    if (data != null) {
      store.balancePaise = data['balancePaise'] as int;
      store.watchlists
        ..clear()
        ..addAll(
          (data['watchlists'] as List<dynamic>).map(
            (item) => Watchlist.fromJson(item as Map<String, dynamic>),
          ),
        );
      for (final item in data['holdings'] as List<dynamic>) {
        final holding = Holding.fromJson(item as Map<String, dynamic>);
        store.holdings[holding.symbol] = holding;
      }
      store.orders.addAll(
        (data['orders'] as List<dynamic>).map(
          (item) => TradeOrder.fromJson(item as Map<String, dynamic>),
        ),
      );
    } else {
      store.watchlists.add(
        Watchlist(
          id: 'watchlist-default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
        ),
      );
    }
    if (startFeed) store.market.start();
    return store;
  }

  Quote quote(String symbol) => market.quotes[symbol]!.value;

  Future<void> createWatchlist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter a watchlist name.');
    watchlists.add(
      Watchlist(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        symbols: [],
      ),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> renameWatchlist(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Enter a watchlist name.');
    _watchlist(id).name = trimmed;
    notifyListeners();
    await _persist();
  }

  Future<void> deleteWatchlist(String id) async {
    watchlists.removeWhere((watchlist) => watchlist.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> addToWatchlist(String id, String symbol) async {
    final list = _watchlist(id);
    if (!instruments.any((instrument) => instrument.symbol == symbol)) {
      throw ArgumentError('Unknown stock: $symbol');
    }
    if (list.symbols.contains(symbol)) return;
    list.symbols.add(symbol);
    notifyListeners();
    await _persist();
  }

  Future<void> removeFromWatchlist(String id, String symbol) async {
    _watchlist(id).symbols.remove(symbol);
    notifyListeners();
    await _persist();
  }

  Future<void> reorderWatchlist(String id, int oldIndex, int newIndex) async {
    final symbols = _watchlist(id).symbols;
    final symbol = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, symbol);
    notifyListeners();
    await _persist();
  }

  Future<void> placeOrder({
    required String symbol,
    required TradeSide side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }
    final instrumentExists = instruments.any(
      (instrument) => instrument.symbol == symbol,
    );
    if (!instrumentExists) throw ArgumentError('Unknown stock: $symbol');
    final executionPrice = quote(symbol).pricePaise;
    final value = executionPrice * quantity;
    final existingHolding = holdings[symbol];
    final previousBalance = balancePaise;
    final previousHolding = existingHolding == null
        ? null
        : Holding(
            symbol: existingHolding.symbol,
            quantity: existingHolding.quantity,
            averagePricePaise: existingHolding.averagePricePaise,
          );
    if (side == TradeSide.buy) {
      if (value > balancePaise) {
        throw StateError('Insufficient balance for this order.');
      }
      balancePaise -= value;
      if (existingHolding == null) {
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: quantity,
          averagePricePaise: executionPrice,
        );
      } else {
        final newQuantity = existingHolding.quantity + quantity;
        existingHolding.averagePricePaise =
            (existingHolding.quantity * existingHolding.averagePricePaise +
                value +
                newQuantity ~/ 2) ~/
            newQuantity;
        existingHolding.quantity = newQuantity;
      }
    } else {
      if (existingHolding == null || quantity > existingHolding.quantity) {
        throw StateError('You do not hold enough shares to sell.');
      }
      existingHolding.quantity -= quantity;
      if (existingHolding.quantity == 0) holdings.remove(symbol);
    }
    orders.insert(
      0,
      TradeOrder(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        symbol: symbol,
        side: side,
        quantity: quantity,
        pricePaise: executionPrice,
        createdAt: DateTime.now(),
      ),
    );
    try {
      await _persist();
    } on Object {
      balancePaise = previousBalance;
      if (previousHolding == null) {
        holdings.remove(symbol);
      } else {
        holdings[symbol] = previousHolding;
      }
      orders.removeAt(0);
      rethrow;
    }
    portfolioRevision.value++;
    notifyListeners();
  }

  Watchlist _watchlist(String id) =>
      watchlists.firstWhere((list) => list.id == id);

  Future<void> _persist() => _storage.writeState({
    'balancePaise': balancePaise,
    'watchlists': watchlists.map((list) => list.toJson()).toList(),
    'holdings': holdings.values.map((holding) => holding.toJson()).toList(),
    'orders': orders.map((order) => order.toJson()).toList(),
  });

  @override
  void dispose() {
    market.dispose();
    portfolioRevision.dispose();
    super.dispose();
  }
}
