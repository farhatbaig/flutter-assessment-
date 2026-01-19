import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  Future<List<Map<String, dynamic>>> getMarketData() async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.baseUrl}${AppConstants.marketDataEndpoint}',
            ),
          )
          .timeout(const Duration(seconds: AppConstants.requestTimeoutSeconds));
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final data = List<Map<String, dynamic>>.from(jsonData['data']);
        await _cacheMarketData(data);
        return data;
      }
      
      throw Exception(
        '${ErrorMessages.failedToLoad}: ${response.statusCode}',
      );
    } catch (e) {
      final cached = await _getCachedMarketData();
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
      throw Exception('${ErrorMessages.failedToConnect}: $e');
    }
  }

  Future<void> _cacheMarketData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(CacheKeys.marketData, json.encode(data));
    await prefs.setString(
      CacheKeys.marketDataUpdatedAt,
      DateTime.now().toIso8601String(),
    );
  }

  Future<List<Map<String, dynamic>>?> _getCachedMarketData() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(CacheKeys.marketData);
    if (cached == null) {
      return null;
    }
    final decoded = json.decode(cached);
    return List<Map<String, dynamic>>.from(decoded);
  }
}
