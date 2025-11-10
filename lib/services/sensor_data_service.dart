import 'package:flutter/foundation.dart';
import 'dart:math';
import 'dart:async';
import 'api_service.dart';
import 'mqtt_service.dart';

enum WasteType { organic, inorganic, hazardous }

class SensorReading {
  final DateTime timestamp;
  final double value;
  final String unit;

  SensorReading({
    required this.timestamp,
    required this.value,
    required this.unit,
  });
}

class WasteClassification {
  final DateTime timestamp;
  final double weight;
  final WasteType type;
  final Map<String, double> sensorValues;

  WasteClassification({
    required this.timestamp,
    required this.weight,
    required this.type,
    required this.sensorValues,
  });

  String get typeString {
    switch (type) {
      case WasteType.organic:
        return 'Organik';
      case WasteType.inorganic:
        return 'Anorganik';
      case WasteType.hazardous:
        return 'B3 (Berbahaya)';
    }
  }

  String get typeDescription {
    switch (type) {
      case WasteType.organic:
        return 'Sampah organik/basah yang dapat terurai';
      case WasteType.inorganic:
        return 'Sampah anorganik/kering yang tidak mudah terurai';
      case WasteType.hazardous:
        return 'Sampah berbahaya yang memerlukan penanganan khusus';
    }
  }
}

class SensorDataService extends ChangeNotifier {
  // Services
  ApiService? _apiService;
  MqttService? _mqttService;

  // Current sensor readings
  double _currentWeight = 0.0;
  double _gasLevel = 0.0; // MQ-135 (ppm)
  double _moistureLevel = 0.0; // Soil Moisture (%)
  bool _metalDetected = false; // Metal Sensor
  double _temperature = 25.0; // Temperature (°C)
  double _humidity = 60.0; // Humidity (%)

  // Current classification
  WasteType _currentWasteType = WasteType.organic;
  bool _isClassifying = false;
  double _classificationConfidence = 0.0;

  // Historical data
  final List<SensorReading> _weightHistory = [];
  final List<SensorReading> _gasHistory = [];
  final List<SensorReading> _moistureHistory = [];
  final List<WasteClassification> _classificationHistory = [];

  // Data source configuration
  bool _useApiData = true;
  bool _useMqttData = true;
  bool _useSimulatedData = false;

  // Timers
  Timer? _apiPollingTimer;
  Timer? _simulationTimer;

  // Data freshness
  DateTime? _lastDataUpdate;
  bool _isDataStale = false;

  // Getters
  double get currentWeight => _currentWeight;
  double get gasLevel => _gasLevel;
  double get moistureLevel => _moistureLevel;
  bool get metalDetected => _metalDetected;
  double get temperature => _temperature;
  double get humidity => _humidity;
  WasteType get currentWasteType => _currentWasteType;
  bool get isClassifying => _isClassifying;
  double get classificationConfidence => _classificationConfidence;
  bool get isDataStale => _isDataStale;
  DateTime? get lastDataUpdate => _lastDataUpdate;
  
  List<SensorReading> get weightHistory => List.unmodifiable(_weightHistory);
  List<SensorReading> get gasHistory => List.unmodifiable(_gasHistory);
  List<SensorReading> get moistureHistory => List.unmodifiable(_moistureHistory);
  List<WasteClassification> get classificationHistory => List.unmodifiable(_classificationHistory);

  // Configuration getters
  bool get useApiData => _useApiData;
  bool get useMqttData => _useMqttData;
  bool get useSimulatedData => _useSimulatedData;

  String get currentWasteTypeString {
    switch (_currentWasteType) {
      case WasteType.organic:
        return 'Organik';
      case WasteType.inorganic:
        return 'Anorganik';
      case WasteType.hazardous:
        return 'B3 (Berbahaya)';
    }
  }

  String get sensorStatus {
    if (_isClassifying) return 'Mengklasifikasi...';
    if (_currentWeight > 0.1) return 'Sampah Terdeteksi';
    return 'Siap';
  }

  SensorDataService({ApiService? apiService, MqttService? mqttService}) {
    _apiService = apiService;
    _mqttService = mqttService;
    
    // Setup MQTT callbacks if available
    if (_mqttService != null) {
      _mqttService!.onSensorDataReceived = _onMqttSensorData;
      _mqttService!.onClassificationReceived = _onMqttClassification;
    }
    
    _initializeDataSources();
  }

  void _initializeDataSources() {
    if (_useApiData && _apiService != null) {
      _startApiPolling();
    }
    
    if (_useMqttData && _mqttService != null) {
      // MQTT data will come through callbacks
      print('MQTT data source initialized');
    }
    
    if (_useSimulatedData) {
      _startSimulation();
    }
    
    // If no data sources are available, enable simulation as fallback
    if (!_useApiData && !_useMqttData && !_useSimulatedData) {
      _useSimulatedData = true;
      _startSimulation();
      print('No data sources available, enabling simulation mode');
    }
  }

  void _startApiPolling() {
    // Poll API every 5 seconds
    _apiPollingTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      await _fetchApiData();
    });
    
    // Initial fetch
    _fetchApiData();
  }

  Future<void> _fetchApiData() async {
    if (_apiService == null || !_useApiData) return;
    
    try {
      final sensorData = await _apiService!.getSensorData();
      if (sensorData != null) {
        _updateFromApiData(sensorData);
      }
      
      final classificationData = await _apiService!.getWasteClassification();
      if (classificationData != null) {
        _updateFromClassificationData(classificationData);
      }
    } catch (e) {
      print('Error fetching API data: $e');
      _markDataAsStale();
      
      // If API fails and no other data sources are active, enable simulation
      if (!_useMqttData && !_useSimulatedData) {
        _useSimulatedData = true;
        _startSimulation();
        print('API failed, enabling simulation mode as fallback');
      }
    }
  }

  void _updateFromApiData(Map<String, dynamic> apiData) {
    final parsedData = _apiService!.parseSensorData(apiData);
    _updateSensorReadings(parsedData);
  }

  void _updateFromClassificationData(Map<String, dynamic> classificationData) {
    final parsedData = _apiService!.parseClassificationData(classificationData);
    _updateClassification(parsedData);
  }

  void _onMqttSensorData(Map<String, dynamic> sensorData) {
    if (!_useMqttData) return;
    
    print('Received MQTT sensor data: $sensorData');
    _updateSensorReadings(sensorData);
  }

  void _onMqttClassification(Map<String, dynamic> classificationData) {
    if (!_useMqttData) return;
    
    print('Received MQTT classification: $classificationData');
    _updateClassification(classificationData);
  }

  void _updateSensorReadings(Map<String, dynamic> data) {
    final now = DateTime.now();
    
    _currentWeight = (data['weight'] ?? _currentWeight).toDouble();
    _gasLevel = (data['gas_level'] ?? _gasLevel).toDouble();
    _moistureLevel = (data['moisture_level'] ?? _moistureLevel).toDouble();
    _metalDetected = data['metal_detected'] ?? _metalDetected;
    _temperature = (data['temperature'] ?? _temperature).toDouble();
    _humidity = (data['humidity'] ?? _humidity).toDouble();
    
    // Update history
    _addToHistory(now);
    
    // Update data freshness
    _lastDataUpdate = now;
    _isDataStale = false;
    
    // Classify if weight is significant and auto-classification is enabled
    if (_currentWeight > 0.1) {
      _classifyWaste();
    }
    
    notifyListeners();
  }

  void _updateClassification(Map<String, dynamic> data) {
    final wasteTypeString = data['waste_type'] ?? 'unknown';
    _currentWasteType = _parseWasteType(wasteTypeString);
    _classificationConfidence = (data['confidence'] ?? 0.0).toDouble();
    
    // Add to classification history
    _addClassificationToHistory(data);
    
    notifyListeners();
  }

  WasteType _parseWasteType(String wasteTypeString) {
    switch (wasteTypeString.toLowerCase()) {
      case 'organic':
      case 'organik':
        return WasteType.organic;
      case 'inorganic':
      case 'anorganik':
        return WasteType.inorganic;
      case 'hazardous':
      case 'b3':
      case 'berbahaya':
        return WasteType.hazardous;
      default:
        return WasteType.organic;
    }
  }

  void _addToHistory(DateTime timestamp) {
    _weightHistory.add(SensorReading(
      timestamp: timestamp,
      value: _currentWeight,
      unit: 'kg',
    ));
    _gasHistory.add(SensorReading(
      timestamp: timestamp,
      value: _gasLevel,
      unit: 'ppm',
    ));
    _moistureHistory.add(SensorReading(
      timestamp: timestamp,
      value: _moistureLevel,
      unit: '%',
    ));

    // Keep only last 50 readings
    if (_weightHistory.length > 50) _weightHistory.removeAt(0);
    if (_gasHistory.length > 50) _gasHistory.removeAt(0);
    if (_moistureHistory.length > 50) _moistureHistory.removeAt(0);
  }

  void _addClassificationToHistory(Map<String, dynamic> data) {
    _classificationHistory.add(WasteClassification(
      timestamp: DateTime.parse(data['classification_time'] ?? DateTime.now().toIso8601String()),
      weight: _currentWeight,
      type: _currentWasteType,
      sensorValues: {
        'gas': _gasLevel,
        'moisture': _moistureLevel,
        'temperature': _temperature,
        'humidity': _humidity,
      },
    ));

    // Keep only last 100 classifications
    if (_classificationHistory.length > 100) {
      _classificationHistory.removeAt(0);
    }
  }

  void _markDataAsStale() {
    _isDataStale = true;
    notifyListeners();
  }

  void _startSimulation() {
    // Simulate sensor data updates every 2 seconds
    _simulationTimer = Timer.periodic(Duration(seconds: 2), (timer) {
      _updateSimulatedData();
    });
  }

  void _updateSimulatedData() {
    final random = Random();
    final now = DateTime.now();

    // Simulate weight changes (0-5 kg)
    if (random.nextDouble() < 0.3) { // 30% chance of weight change
      _currentWeight = random.nextDouble() * 5.0;
    } else if (_currentWeight > 0.1) {
      _currentWeight = max(0.0, _currentWeight + (random.nextDouble() - 0.5) * 0.5);
    }

    // Simulate gas sensor (0-1000 ppm)
    _gasLevel = 50 + random.nextDouble() * 200;
    if (_currentWeight > 2.0) {
      _gasLevel += random.nextDouble() * 300; // Higher gas when more waste
    }

    // Simulate moisture sensor (0-100%)
    _moistureLevel = 30 + random.nextDouble() * 40;
    if (_currentWasteType == WasteType.organic) {
      _moistureLevel += 20; // Organic waste is more moist
    }

    // Simulate metal detection
    _metalDetected = random.nextDouble() < 0.1; // 10% chance

    // Simulate temperature and humidity
    _temperature = 20 + random.nextDouble() * 15;
    _humidity = 40 + random.nextDouble() * 40;

    // Add to history
    _weightHistory.add(SensorReading(
      timestamp: now,
      value: _currentWeight,
      unit: 'kg',
    ));
    _gasHistory.add(SensorReading(
      timestamp: now,
      value: _gasLevel,
      unit: 'ppm',
    ));
    _moistureHistory.add(SensorReading(
      timestamp: now,
      value: _moistureLevel,
      unit: '%',
    ));

    // Keep only last 50 readings
    if (_weightHistory.length > 50) _weightHistory.removeAt(0);
    if (_gasHistory.length > 50) _gasHistory.removeAt(0);
    if (_moistureHistory.length > 50) _moistureHistory.removeAt(0);

    // Classify waste if weight is significant
    if (_currentWeight > 0.1) {
      _classifyWaste();
    }

    notifyListeners();
  }

  void _classifyWaste() {
    _isClassifying = true;
    
    // Simple classification logic based on sensor readings
    if (_metalDetected || _gasLevel > 500) {
      _currentWasteType = WasteType.hazardous;
    } else if (_moistureLevel > 70) {
      _currentWasteType = WasteType.organic;
    } else {
      _currentWasteType = WasteType.inorganic;
    }

    // Add to classification history
    _classificationHistory.add(WasteClassification(
      timestamp: DateTime.now(),
      weight: _currentWeight,
      type: _currentWasteType,
      sensorValues: {
        'gas': _gasLevel,
        'moisture': _moistureLevel,
        'temperature': _temperature,
        'humidity': _humidity,
      },
    ));

    // Keep only last 100 classifications
    if (_classificationHistory.length > 100) {
      _classificationHistory.removeAt(0);
    }

    _isClassifying = false;
  }

  void calibrateSensors() {
    // Simulate calibration
    _isClassifying = true;
    notifyListeners();
    
    Timer(Duration(seconds: 3), () {
      _isClassifying = false;
      notifyListeners();
    });
  }

  Map<String, dynamic> getCurrentSensorData() {
    return {
      'weight': _currentWeight,
      'gas': _gasLevel,
      'moisture': _moistureLevel,
      'metal': _metalDetected,
      'temperature': _temperature,
      'humidity': _humidity,
      'wasteType': currentWasteTypeString,
    };
  }

  // Configuration methods
  void setDataSources({bool? useApi, bool? useMqtt, bool? useSimulated}) {
    bool needsRestart = false;
    
    if (useApi != null && useApi != _useApiData) {
      _useApiData = useApi;
      needsRestart = true;
    }
    
    if (useMqtt != null && useMqtt != _useMqttData) {
      _useMqttData = useMqtt;
      needsRestart = true;
    }
    
    if (useSimulated != null && useSimulated != _useSimulatedData) {
      _useSimulatedData = useSimulated;
      needsRestart = true;
    }
    
    if (needsRestart) {
      _stopAllTimers();
      _initializeDataSources();
    }
  }

  void setServices({ApiService? apiService, MqttService? mqttService}) {
    _apiService = apiService;
    _mqttService = mqttService;
    
    // Setup MQTT callbacks if available
    if (_mqttService != null) {
      _mqttService!.onSensorDataReceived = _onMqttSensorData;
      _mqttService!.onClassificationReceived = _onMqttClassification;
    }
  }

  // Manual data refresh
  Future<void> refreshData() async {
    if (_useApiData && _apiService != null) {
      await _fetchApiData();
    }
    
    if (_useMqttData && _mqttService != null) {
      _mqttService!.requestSensorData();
    }
  }

  // Manual classification request
  Future<void> requestClassification() async {
    _isClassifying = true;
    notifyListeners();
    
    if (_useMqttData && _mqttService != null) {
      _mqttService!.requestClassification();
    } else {
      // Fallback to local classification
      _classifyWaste();
    }
  }

  // Calibration methods
  Future<void> calibrateSensor(String sensorType, {Map<String, dynamic>? calibrationData}) async {
    _isClassifying = true;
    notifyListeners();
    
    final calibData = calibrationData ?? {
      'timestamp': DateTime.now().toIso8601String(),
      'sensor_type': sensorType,
    };
    
    // Send calibration command via MQTT
    if (_useMqttData && _mqttService != null) {
      _mqttService!.sendCalibrationCommand(sensorType, calibData);
    }
    
    // Send calibration via API
    if (_useApiData && _apiService != null) {
      await _apiService!.sendSensorCalibration(sensorType, calibData);
    }
    
    // Simulate calibration delay
    Timer(Duration(seconds: 3), () {
      _isClassifying = false;
      notifyListeners();
    });
  }

  void resetClassification() {
    _currentWeight = 0.0;
    _currentWasteType = WasteType.organic;
    _classificationConfidence = 0.0;
    _isClassifying = false;
    
    // Send reset command via MQTT
    if (_useMqttData && _mqttService != null) {
      _mqttService!.sendResetCommand();
    }
    
    notifyListeners();
  }

  // History management
  Future<void> loadHistoryFromApi({DateTime? startDate, DateTime? endDate}) async {
    if (_apiService == null) return;
    
    try {
      final history = await _apiService!.getHistory(
        startDate: startDate,
        endDate: endDate,
      );
      
      if (history != null) {
        _classificationHistory.clear();
        for (final item in history) {
          _classificationHistory.add(WasteClassification(
            timestamp: DateTime.parse(item['timestamp']),
            weight: (item['weight'] ?? 0.0).toDouble(),
            type: _parseWasteType(item['waste_type'] ?? 'unknown'),
            sensorValues: Map<String, double>.from(item['sensor_values'] ?? {}),
          ));
        }
        notifyListeners();
      }
    } catch (e) {
      print('Error loading history from API: $e');
    }
  }

  void _stopAllTimers() {
    _apiPollingTimer?.cancel();
    _simulationTimer?.cancel();
  }

  @override
  void dispose() {
    _stopAllTimers();
    super.dispose();
  }
}
