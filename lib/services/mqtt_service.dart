import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'dart:convert';

class MqttService extends ChangeNotifier {
  MqttServerClient? _client;
  bool _isConnected = false;
  String _connectionStatus = 'Disconnected';
  String _lastMessage = '';
  Map<String, dynamic> _lastSensorData = {};
  Function(Map<String, dynamic>)? onSensorDataReceived;
  Function(Map<String, dynamic>)? onClassificationReceived;

  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;
  String get lastMessage => _lastMessage;
  Map<String, dynamic> get lastSensorData => _lastSensorData;

  // MQTT Configuration - dapat dikonfigurasi dari settings
  String _broker = 'broker.hivemq.com'; // Default public broker
  int _port = 1883;
  String _clientId = 'waste_classification_app_${DateTime.now().millisecondsSinceEpoch}';
  String _username = '';
  String _password = '';
  
  // Topics - dapat dikonfigurasi sesuai dengan sistem IoT Anda
  static const String _sensorDataTopic = 'waste_classification/sensor_data';
  static const String _classificationTopic = 'waste_classification/classification';
  static const String _commandTopic = 'waste_classification/commands';
  static const String _statusTopic = 'waste_classification/status';
  static const String _calibrationTopic = 'waste_classification/calibration';
  static const String _configTopic = 'waste_classification/config';

  Future<void> connect({String? broker, int? port, String? username, String? password}) async {
    try {
      // Update configuration if provided
      if (broker != null) _broker = broker;
      if (port != null) _port = port;
      if (username != null) _username = username;
      if (password != null) _password = password;

      _client = MqttServerClient(_broker, _clientId);
      _client!.port = _port;
      _client!.keepAlivePeriod = 30;
      _client!.autoReconnect = true;
      _client!.onDisconnected = _onDisconnected;
      _client!.onConnected = _onConnected;
      
      // Set security context for web platform
      if (kIsWeb) {
        _client!.secure = false; // Use non-secure connection for web
      } else {
        _client!.secure = false; // Use non-secure connection for development
        _client!.onBadCertificate = (dynamic certificate) => true; // Accept all certificates for development
      }
      
      _updateConnectionStatus('Connecting to $_broker:$_port...');
      
      final connMessage = MqttConnectMessage()
          .withClientIdentifier(_clientId)
          .startClean()
          .withWillQos(MqttQos.atLeastOnce);
      
      // Add authentication if provided
      if (_username.isNotEmpty && _password.isNotEmpty) {
        connMessage.authenticateAs(_username, _password);
      }
      
      _client!.connectionMessage = connMessage;
      
      await _client!.connect();
      
      if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
        _isConnected = true;
        _updateConnectionStatus('Connected to MQTT Broker');
        
        // Subscribe to topics
        _subscribeToTopics();
        
        // Listen to messages
        _client!.updates!.listen(_onMessage);
      }
    } catch (e) {
      _isConnected = false;
      _updateConnectionStatus('Connection Failed: ${e.toString()}');
      print('MQTT Connection Error: $e');
    }
  }

  void _onConnected() {
    print('MQTT Connected');
    _isConnected = true;
    _updateConnectionStatus('Connected to MQTT Broker');
  }

  void _onDisconnected() {
    print('MQTT Disconnected');
    _isConnected = false;
    _updateConnectionStatus('Disconnected from MQTT Broker');
  }

  void _subscribeToTopics() {
    _client!.subscribe(_sensorDataTopic, MqttQos.atLeastOnce);
    _client!.subscribe(_classificationTopic, MqttQos.atLeastOnce);
    _client!.subscribe(_statusTopic, MqttQos.atLeastOnce);
    _client!.subscribe(_calibrationTopic, MqttQos.atLeastOnce);
    _client!.subscribe(_configTopic, MqttQos.atLeastOnce);
    
    print('Subscribed to MQTT topics:');
    print('- $_sensorDataTopic');
    print('- $_classificationTopic');
    print('- $_statusTopic');
    print('- $_calibrationTopic');
    print('- $_configTopic');
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> messages) {
    final message = messages[0];
    final payload = message.payload as MqttPublishMessage;
    
    final messageText = String.fromCharCodes(payload.payload.message);
    _lastMessage = '${message.topic}: $messageText';
    
    // Process different message types
    _processMessage(message.topic, messageText);
    
    notifyListeners();
  }

  void _processMessage(String topic, String messageText) {
    try {
      final data = json.decode(messageText);
      
      switch (topic) {
        case _sensorDataTopic:
          _processSensorData(data);
          break;
        case _classificationTopic:
          _processClassificationData(data);
          break;
        case _statusTopic:
          _processStatusData(data);
          break;
        case _calibrationTopic:
          _processCalibrationData(data);
          break;
        case _configTopic:
          _processConfigData(data);
          break;
        default:
          print('Unknown topic: $topic');
      }
    } catch (e) {
      print('Error processing MQTT message: $e');
      print('Topic: $topic');
      print('Message: $messageText');
    }
  }

  void _processSensorData(Map<String, dynamic> data) {
    _lastSensorData = {
      'weight': (data['weight'] ?? 0.0).toDouble(),
      'gas_level': (data['gas_level'] ?? 0.0).toDouble(),
      'moisture_level': (data['moisture_level'] ?? 0.0).toDouble(),
      'metal_detected': data['metal_detected'] ?? false,
      'temperature': (data['temperature'] ?? 25.0).toDouble(),
      'humidity': (data['humidity'] ?? 60.0).toDouble(),
      'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
    };
    
    // Notify callback if set
    if (onSensorDataReceived != null) {
      onSensorDataReceived!(_lastSensorData);
    }
    
    print('Sensor data received: $_lastSensorData');
  }

  void _processClassificationData(Map<String, dynamic> data) {
    final classificationData = {
      'waste_type': data['waste_type'] ?? 'unknown',
      'confidence': (data['confidence'] ?? 0.0).toDouble(),
      'classification_time': data['classification_time'] ?? DateTime.now().toIso8601String(),
      'sensor_readings': data['sensor_readings'] ?? {},
    };
    
    // Notify callback if set
    if (onClassificationReceived != null) {
      onClassificationReceived!(classificationData);
    }
    
    print('Classification received: $classificationData');
  }

  void _processStatusData(Map<String, dynamic> data) {
    print('Status update: $data');
  }

  void _processCalibrationData(Map<String, dynamic> data) {
    print('Calibration update: $data');
  }

  void _processConfigData(Map<String, dynamic> data) {
    print('Config update: $data');
  }

  void publishMessage(String topic, String message) {
    if (_isConnected && _client != null) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(message);
      _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
    }
  }

  void _updateConnectionStatus(String status) {
    _connectionStatus = status;
    notifyListeners();
  }

  void disconnect() {
    if (_client != null) {
      _client!.disconnect();
      _isConnected = false;
      _updateConnectionStatus('Disconnected');
    }
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }

  // Convenience methods for publishing commands and data
  void sendCalibrationCommand(String sensorType, Map<String, dynamic> calibrationData) {
    final command = {
      'command': 'calibrate',
      'sensor_type': sensorType,
      'calibration_data': calibrationData,
      'timestamp': DateTime.now().toIso8601String(),
    };
    publishMessage(_commandTopic, json.encode(command));
  }

  void sendResetCommand() {
    final command = {
      'command': 'reset',
      'timestamp': DateTime.now().toIso8601String(),
    };
    publishMessage(_commandTopic, json.encode(command));
  }

  void sendConfigUpdate(Map<String, dynamic> config) {
    final configData = {
      'config': config,
      'timestamp': DateTime.now().toIso8601String(),
    };
    publishMessage(_configTopic, json.encode(configData));
  }

  void requestSensorData() {
    final command = {
      'command': 'get_sensor_data',
      'timestamp': DateTime.now().toIso8601String(),
    };
    publishMessage(_commandTopic, json.encode(command));
  }

  void requestClassification() {
    final command = {
      'command': 'classify',
      'timestamp': DateTime.now().toIso8601String(),
    };
    publishMessage(_commandTopic, json.encode(command));
  }

  // Configuration methods
  void updateBrokerConfig(String broker, int port, {String? username, String? password}) {
    _broker = broker;
    _port = port;
    if (username != null) _username = username;
    if (password != null) _password = password;
  }

  Map<String, dynamic> getBrokerConfig() {
    return {
      'broker': _broker,
      'port': _port,
      'username': _username,
      'has_password': _password.isNotEmpty,
    };
  }
}
