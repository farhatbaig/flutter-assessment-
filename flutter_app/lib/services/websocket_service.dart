import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/constants.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  final _statusController = StreamController<bool>.broadcast();
  bool _isConnected = false;
  int _messageCount = 0;
  DateTime? _lastMessageTime;
  
  Stream<Map<String, dynamic>> get stream => _controller.stream;
  Stream<bool> get statusStream => _statusController.stream;
  bool get isConnected => _isConnected;
  
  void connect() {
    try {
      debugPrint('🔌 WebSocket: Attempting to connect to ${AppConstants.wsUrl}');
      
      _channel = WebSocketChannel.connect(
        Uri.parse(AppConstants.wsUrl),
      );
      
      _isConnected = true;
      _statusController.add(true);
      debugPrint('✅ WebSocket: Connection established');
      
      _channel!.stream.listen(
        (message) {
          _messageCount++;
          _lastMessageTime = DateTime.now();
          
          try {
            debugPrint('📨 WebSocket: Message #$_messageCount received');
            debugPrint('📝 WebSocket: Raw message: ${message.toString().substring(0, message.toString().length > 200 ? 200 : message.toString().length)}...');
            
            final data = json.decode(message as String);
            debugPrint('📋 WebSocket: Message type: ${data['type']}');
            
            if (data['type'] == 'market_update') {
              debugPrint('✅ WebSocket: Market update received');
              if (data['data'] != null) {
                final marketData = data['data'];
                if (marketData is Map) {
                  debugPrint('   Symbol: ${marketData['symbol']}');
                  debugPrint('   Price: ${marketData['price']}');
                  debugPrint('   Change: ${marketData['change24h']}');
                } else if (marketData is List) {
                  debugPrint('   Received ${marketData.length} symbols');
                }
              }
              _controller.add(data);
            } else {
              debugPrint('⚠️ WebSocket: Unknown message type: ${data['type']}');
            }
          } catch (e, stackTrace) {
            debugPrint('❌ WebSocket: Error parsing message: $e');
            debugPrint('Stack trace: $stackTrace');
          }
        },
        onError: (error) {
          debugPrint('❌ WebSocket: Error occurred: $error');
          _isConnected = false;
          _statusController.add(false);
        },
        onDone: () {
          debugPrint('⚠️ WebSocket: Connection closed');
          debugPrint('   Total messages received: $_messageCount');
          debugPrint('   Last message at: $_lastMessageTime');
          _isConnected = false;
          _statusController.add(false);
        },
      );
      
      debugPrint('👂 WebSocket: Listening for messages...');
    } catch (e, stackTrace) {
      debugPrint('❌ WebSocket: Failed to connect: $e');
      debugPrint('Stack trace: $stackTrace');
      _isConnected = false;
      _statusController.add(false);
    }
  }
  
  void disconnect() {
    debugPrint('🔌 WebSocket: Disconnecting...');
    _channel?.sink.close();
    _isConnected = false;
    _statusController.add(false);
    debugPrint('✅ WebSocket: Disconnected');
  }
  
  void dispose() {
    debugPrint('🗑️ WebSocket: Disposing...');
    disconnect();
    _controller.close();
    _statusController.close();
    debugPrint('✅ WebSocket: Disposed');
  }
  
  // Helper method to check WebSocket health
  Map<String, dynamic> getStatus() {
    return {
      'isConnected': _isConnected,
      'messageCount': _messageCount,
      'lastMessageTime': _lastMessageTime?.toIso8601String(),
      'wsUrl': AppConstants.wsUrl,
    };
  }
}
