class AppConstants {
  // API Configuration
  // Web, iOS simulator use localhost
  // For Android emulator, change to 10.0.2.2
  static const String baseUrl = 'http://localhost:3000/api';
  static const String wsUrl = 'ws://localhost:3000';

  // For Android emulator, uncomment these:
  // static const String baseUrl = 'http://10.0.2.2:3000/api';
  // static const String wsUrl = 'ws://10.0.2.2:3000';

  // API Endpoints
  static const String marketDataEndpoint = '/market-data';
  static const String analyticsEndpoint = '/analytics';
  static const String portfolioEndpoint = '/portfolio';

  // Cache
  static const int requestTimeoutSeconds = 12;

  // Timeframes
  static const List<String> timeframes = ['1h', '4h', '1d', '7d', '30d'];

  // Colors
  static const int positiveColor = 0xFF4CAF50; // Green
  static const int negativeColor = 0xFFF44336; // Red
}

class CacheKeys {
  static const String marketData = 'cached_market_data';
  static const String marketDataUpdatedAt = 'cached_market_data_updated_at';
}

class AppStrings {
  static const String appName = 'PulseNow';
  static const String searchHint = 'Search symbols...';
  static const String sortBy = 'Sort by';
  static const String sortSymbol = 'Symbol';
  static const String sortPrice = 'Price';
  static const String sortChange = '24h Change';
  static const String liveUpdates = 'Live Updates Active';
  static const String loading = 'Loading...';
  static const String noData = 'No market data available';
  static const String retry = 'Retry';
  static const String errorPrefix = 'Error:';
  static const String detailTitle = 'Market Details';
  static const String price = 'Price';
  static const String change24h = '24h Change';
  static const String percentChange = '24h %';
  static const String volume = 'Volume';
  static const String lastUpdated = 'Last Updated';
  static const String lightMode = 'Light mode';
  static const String darkMode = 'Dark mode';
}

class ErrorMessages {
  static const String failedToLoad = 'Failed to load market data';
  static const String failedToConnect = 'Failed to connect to server';
}
