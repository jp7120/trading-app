class Watchlist {
  Watchlist({required this.id, required this.name, required this.symbols});

  final String id;
  String name;
  final List<String> symbols;

  Map<String, Object> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
    id: json['id'] as String,
    name: json['name'] as String,
    symbols: (json['symbols'] as List<dynamic>).cast<String>(),
  );
}
