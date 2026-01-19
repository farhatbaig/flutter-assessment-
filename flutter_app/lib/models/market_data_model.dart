class MarketData {
  final String symbol;
  final double price;
  final double change24h;
  final double changePercent24h;
  final double volume;
  final DateTime? lastUpdated;

  MarketData({
    required this.symbol,
    required this.price,
    required this.change24h,
    required this.changePercent24h,
    required this.volume,
    this.lastUpdated,
  });

  factory MarketData.fromJson(Map<String, dynamic> json) {
    return MarketData(
      symbol: json['symbol'] as String,
      price: _toDouble(json['price']),
      change24h: _toDouble(json['change24h']),
      changePercent24h: _toDouble(
        json['changePercent24h'] ?? json['change24h'],
      ),
      volume: _toDouble(json['volume']),
      lastUpdated: _parseDate(json['timestamp']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  bool get isPositive => change24h >= 0;
}
