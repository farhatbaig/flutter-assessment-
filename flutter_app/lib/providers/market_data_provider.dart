import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';
import '../models/market_data_model.dart';

class MarketDataProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final WebSocketService _webSocketService = WebSocketService();
  Timer? _refreshTimer;
  
  List<MarketData> _marketData = [];
  bool _isLoading = false;
  String? _error;
  bool _isWebSocketConnected = false;
  String _searchQuery = '';
  SortOption _sortOption = SortOption.symbol;
  final Map<String, DateTime> _lastUpdateAt = {};
  final Map<String, bool> _lastUpdateFromWebSocket = {};
  bool _isRefreshingBackground = false;
  
  List<MarketData> get marketData => _marketData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isWebSocketConnected => _isWebSocketConnected;
  SortOption get sortOption => _sortOption;
  String get searchQuery => _searchQuery;

  List<MarketData> get filteredMarketData {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? List<MarketData>.from(_marketData)
        : _marketData
            .where((item) => item.symbol.toLowerCase().contains(query))
            .toList();

    filtered.sort((a, b) {
      switch (_sortOption) {
        case SortOption.price:
          return b.price.compareTo(a.price);
        case SortOption.change:
          return b.change24h.compareTo(a.change24h);
        case SortOption.symbol:
          return a.symbol.compareTo(b.symbol);
      }
    });

    return filtered;
  }
  
  MarketDataProvider() {
    _initWebSocket();
    _startPeriodicRefresh();
  }
  
  void _initWebSocket() {
    _webSocketService.connect();
    _isWebSocketConnected = _webSocketService.isConnected;
    
    _webSocketService.stream.listen((data) {
      // Backend sends 'market_update' with 'data' field
      if (data['type'] == 'market_update' && data['data'] != null) {
        _updateMarketDataFromWebSocket(data['data']);
      }
    });

    _webSocketService.statusStream.listen((isConnected) {
      if (_isWebSocketConnected != isConnected) {
        _isWebSocketConnected = isConnected;
        notifyListeners();
      }
    });
  }
  
  void _updateMarketDataFromWebSocket(dynamic wsData) {
    try {
      final now = DateTime.now();
      if (wsData is List) {
        _marketData = wsData.map((item) => MarketData.fromJson(item)).toList();
        for (final item in _marketData) {
          _lastUpdateAt[item.symbol] = now;
          _lastUpdateFromWebSocket[item.symbol] = true;
        }
      } else if (wsData is Map<String, dynamic>) {
        final newData = MarketData.fromJson(wsData);
        final index = _marketData.indexWhere((item) => item.symbol == newData.symbol);
        if (index != -1) {
          _marketData[index] = newData;
        } else {
          _marketData.add(newData);
        }
        _lastUpdateAt[newData.symbol] = now;
        _lastUpdateFromWebSocket[newData.symbol] = true;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating from WebSocket: $e');
    }
  }
  
  Future<void> loadMarketData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final data = await _apiService.getMarketData();
      _marketData = data.map((json) => MarketData.fromJson(json)).toList();
      final now = DateTime.now();
      for (final item in _marketData) {
        _lastUpdateAt.putIfAbsent(item.symbol, () => now);
        _lastUpdateFromWebSocket.putIfAbsent(item.symbol, () => false);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _refreshNonWebSocketSymbols(),
    );
  }

  Future<void> _refreshNonWebSocketSymbols() async {
    if (_isRefreshingBackground) return;
    _isRefreshingBackground = true;
    try {
      final data = await _apiService.getMarketData();
      final fetched = data.map((json) => MarketData.fromJson(json)).toList();
      final now = DateTime.now();
      for (final item in fetched) {
        final lastWs = _lastUpdateAt[item.symbol];
        final wasWs = _lastUpdateFromWebSocket[item.symbol] ?? false;
        final recentlyWs = wasWs &&
            lastWs != null &&
            now.difference(lastWs).inSeconds <= 6;
        if (recentlyWs) {
          continue;
        }
        final index = _marketData.indexWhere((e) => e.symbol == item.symbol);
        if (index != -1) {
          _marketData[index] = item;
        } else {
          _marketData.add(item);
        }
        _lastUpdateAt[item.symbol] = now;
        _lastUpdateFromWebSocket[item.symbol] = false;
      }
      notifyListeners();
    } catch (_) {
      // Ignore background refresh errors.
    } finally {
      _isRefreshingBackground = false;
    }
  }

  bool isLiveSymbol(String symbol) {
    final last = _lastUpdateAt[symbol];
    final isWs = _lastUpdateFromWebSocket[symbol] ?? false;
    if (last == null || !isWs) return false;
    return DateTime.now().difference(last).inSeconds <= 3;
  }

  bool isRecentlyUpdated(String symbol) {
    final last = _lastUpdateAt[symbol];
    if (last == null) return false;
    return DateTime.now().difference(last).inSeconds <= 2;
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _refreshTimer?.cancel();
    _webSocketService.dispose();
    super.dispose();
  }
}

enum SortOption {
  symbol,
  price,
  change,
}
