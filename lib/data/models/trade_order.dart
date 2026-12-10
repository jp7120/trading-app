class TradeOrder {
  TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.createdAt,
  });

  final String id;
  final String symbol;
  final TradeSide side;
  final int quantity;
  final int pricePaise;
  final DateTime createdAt;
  int get valuePaise => quantity * pricePaise;

  Map<String, Object> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'pricePaise': pricePaise,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TradeOrder.fromJson(Map<String, dynamic> json) => TradeOrder(
    id: json['id'] as String,
    symbol: json['symbol'] as String,
    side: TradeSide.values.byName(json['side'] as String),
    quantity: json['quantity'] as int,
    pricePaise: json['pricePaise'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

enum TradeSide { buy, sell }
