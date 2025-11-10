import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService extends ChangeNotifier {
  String _baseUrl = 'http://localhost:3000/api'; // Default local API untuk development
  String _apiKey = '';
  bool _isConnected = false;
  String _connectionStatus = 'Disconnected';

  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;
  
  Map<String, dynamic>? _lastSensorData;
  
  Map<String, dynamic>? get lastSensorData => _lastSensorData;

  // API Endpoints
  static const String _sensorDataEndpoint = '/sensor-data';
  static const String _wasteClassificationEndpoint = '/waste-classification';
  static const String _historyEndpoint = '/history';
  static const String _configEndpoint = '/config';

  Future<Map<String, dynamic>?> getSensorData() async {
    try {
      _updateConnectionStatus('Fetching sensor data...');
      
      // Try to connect to real API first
      final response = await http.get(
        Uri.parse('$_baseUrl$_sensorDataEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _lastSensorData = data;
        _isConnected = true;
        _updateConnectionStatus('Connected to API');
        return data;
      } else {
        _handleApiError(response.statusCode, response.body);
        return _generateDummySensorData();
      }
    } catch (e) {
      _handleConnectionError(e);
      // Return dummy data if API is not available
      return _generateDummySensorData();
    }
  }

  Future<Map<String, dynamic>?> getWasteClassification() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$_wasteClassificationEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        _handleApiError(response.statusCode, response.body);
        return _generateDummyClassificationData();
      }
    } catch (e) {
      _handleConnectionError(e);
      // Return dummy data if API is not available
      return _generateDummyClassificationData();
    }
  }

  Future<List<Map<String, dynamic>>?> getHistory({
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };
      
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final uri = Uri.parse('$_baseUrl$_historyEndpoint').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      ).timeout(Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['history'] ?? []);
      } else {
        _handleApiError(response.statusCode, response.body);
        return null;
      }
    } catch (e) {
      _handleConnectionError(e);
      return null;
    }
  }

  Future<bool> sendSensorCalibration(String sensorType, Map<String, dynamic> calibrationData) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/calibrate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'sensor_type': sensorType,
          'calibration_data': calibrationData,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      ).timeout(Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      _handleConnectionError(e);
      return false;
    }
  }

  Future<bool> updateConfiguration(Map<String, dynamic> config) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl$_configEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode(config),
      ).timeout(Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      _handleConnectionError(e);
      return false;
    }
  }

  Future<Map<String, dynamic>?> getConfiguration() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$_configEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        _handleApiError(response.statusCode, response.body);
        return null;
      }
    } catch (e) {
      _handleConnectionError(e);
      return null;
    }
  }

  Future<bool> testConnection() async {
    try {
      _updateConnectionStatus('Testing API connection...');
      
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        _isConnected = true;
        _updateConnectionStatus('API connection successful');
        return true;
      } else {
        _isConnected = false;
        _updateConnectionStatus('API connection failed');
        return false;
      }
    } catch (e) {
      _isConnected = false;
      _updateConnectionStatus('API connection error: ${e.toString()}');
      return false;
    }
  }

  // Configuration methods
  void updateConfig(String baseUrl, String apiKey) {
    _baseUrl = baseUrl;
    _apiKey = apiKey;
    notifyListeners();
  }


  void _handleApiError(int statusCode, String responseBody) {
    _isConnected = false;
    String errorMessage;
    
    switch (statusCode) {
      case 400:
        errorMessage = 'Bad Request - Invalid parameters';
        break;
      case 401:
        errorMessage = 'Unauthorized - Check API key';
        break;
      case 403:
        errorMessage = 'Forbidden - Access denied';
        break;
      case 404:
        errorMessage = 'Not Found - Endpoint not available';
        break;
      case 429:
        errorMessage = 'Rate Limited - Too many requests';
        break;
      case 500:
        errorMessage = 'Server Error - Try again later';
        break;
      default:
        errorMessage = 'API Error: $statusCode';
    }
    
    _updateConnectionStatus(errorMessage);
    print('API Error: $statusCode - $responseBody');
  }

  void _handleConnectionError(dynamic error) {
    _isConnected = false;
    String errorMessage;
    
    if (error.toString().contains('TimeoutException')) {
      errorMessage = 'Connection timeout - Check internet';
    } else if (error.toString().contains('SocketException')) {
      errorMessage = 'Network error - Check connection';
    } else {
      errorMessage = 'Connection error: ${error.toString()}';
    }
    
    _updateConnectionStatus(errorMessage);
    print('Connection Error: $error');
  }

  void _updateConnectionStatus(String status) {
    _connectionStatus = status;
    notifyListeners();
  }

  // Method untuk parsing data sensor dari API response
  Map<String, dynamic> parseSensorData(Map<String, dynamic> apiResponse) {
    return {
      'weight': (apiResponse['weight'] ?? 0.0).toDouble(),
      'gas_level': (apiResponse['gas_level'] ?? 0.0).toDouble(),
      'moisture_level': (apiResponse['moisture_level'] ?? 0.0).toDouble(),
      'metal_detected': apiResponse['metal_detected'] ?? false,
      'temperature': (apiResponse['temperature'] ?? 25.0).toDouble(),
      'humidity': (apiResponse['humidity'] ?? 60.0).toDouble(),
      'timestamp': apiResponse['timestamp'] ?? DateTime.now().toIso8601String(),
    };
  }

  // Method untuk parsing data klasifikasi dari API response
  Map<String, dynamic> parseClassificationData(Map<String, dynamic> apiResponse) {
    return {
      'waste_type': apiResponse['waste_type'] ?? 'unknown',
      'confidence': (apiResponse['confidence'] ?? 0.0).toDouble(),
      'classification_time': apiResponse['classification_time'] ?? DateTime.now().toIso8601String(),
      'sensor_readings': apiResponse['sensor_readings'] ?? {},
    };
  }

  // Generate dummy sensor data for testing when API is not available
  Map<String, dynamic> _generateDummySensorData() {
    final now = DateTime.now();
    final random = DateTime.now().millisecondsSinceEpoch % 1000;
    
    _isConnected = false;
    _updateConnectionStatus('Using dummy data - API not available');
    
    return {
      'weight': (0.5 + (random % 200) / 1000).toDouble(), // 0.5 - 0.7 kg
      'gas_level': (50 + (random % 400)).toDouble(), // 50 - 450 ppm
      'moisture_level': (30 + (random % 50)).toDouble(), // 30 - 80%
      'metal_detected': random % 10 < 2, // 20% chance of metal detection
      'temperature': (20 + (random % 15)).toDouble(), // 20 - 35°C
      'humidity': (40 + (random % 40)).toDouble(), // 40 - 80%
      'timestamp': now.toIso8601String(),
      'device_id': 'dummy_device_001',
      'battery_level': (80 + (random % 20)).toDouble(), // 80 - 100%
      'signal_strength': (70 + (random % 30)).toDouble(), // 70 - 100%
    };
  }

  // Generate dummy classification data
  Map<String, dynamic> _generateDummyClassificationData() {
    final wasteTypes = ['organik', 'anorganik', 'B3', 'kertas', 'plastik'];
    final random = DateTime.now().millisecondsSinceEpoch % 1000;
    final selectedType = wasteTypes[random % wasteTypes.length];
    
    return {
      'waste_type': selectedType,
      'confidence': (0.7 + (random % 30) / 100).toDouble(), // 0.7 - 1.0
      'classification_time': DateTime.now().toIso8601String(),
      'sensor_readings': _generateDummySensorData(),
      'recommendations': _getWasteRecommendations(selectedType),
    };
  }

  // Get waste disposal recommendations
  List<String> _getWasteRecommendations(String wasteType) {
    switch (wasteType.toLowerCase()) {
      case 'organik':
        return ['Kompos', 'Biogas', 'Pakan Ternak'];
      case 'anorganik':
        return ['Daur Ulang', 'Tempat Sampah Anorganik'];
      case 'b3':
        return ['Tempat Sampah B3', 'Penanganan Khusus'];
      case 'kertas':
        return ['Daur Ulang Kertas', 'Tempat Sampah Kertas'];
      case 'plastik':
        return ['Daur Ulang Plastik', 'Tempat Sampah Plastik'];
      default:
        return ['Tempat Sampah Umum'];
    }
  }
}
