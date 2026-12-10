class Quote {
  const Quote({
    required this.pricePaise,
    required this.previousClosePaise,
    required this.isUp,
    required this.updatedAt,
  });

  final int pricePaise;
  final int previousClosePaise;
  final bool isUp;
  final DateTime updatedAt;

  int get changePaise => pricePaise - previousClosePaise;
  double get changePercent => changePaise * 100 / previousClosePaise;
}
