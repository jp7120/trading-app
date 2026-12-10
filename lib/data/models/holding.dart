class Holding {
  Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePricePaise,
  });

  final String symbol;
  int quantity;
  int averagePricePaise;

  Map<String, Object> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averagePricePaise': averagePricePaise,
  };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    symbol: json['symbol'] as String,
    quantity: json['quantity'] as int,
    averagePricePaise: json['averagePricePaise'] as int,
  );
}
