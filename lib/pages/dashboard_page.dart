import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/mqtt_service.dart';
import '../services/sensor_data_service.dart';
import '../services/api_service.dart';
import '../widgets/liquid_glass_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> 
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _scaleController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Setup animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOutBack,
    ));
    
    // Start animations
    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    _scaleController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return LiquidGlassBackground(
      gradientColors: const [Color(0xFF00796B), Color(0xFF004D40)],
      gradientBegin: Alignment.topCenter,
      gradientEnd: Alignment.bottomCenter,
      child: Stack(
        children: [
          const LiquidGlassBubble(
            size: 150,
            color: Color(0x1AFFFFFF),
            position: Offset(40, 100),
          ),
          LiquidGlassBubble(
            size: 200,
            color: const Color(0x1448FF48),
            position: Offset(size.width - 240, size.height - 280),
          ),
          const LiquidGlassBubble(
            size: 180,
            color: Color(0x1A80FFE5),
            position: Offset(-30, 520),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(color: Colors.white.withOpacity(0.05)),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  'Dashboard Sampah',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontSize: 20,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Consumer<MqttService>(
                  builder: (context, mqttService, child) {
                    return ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        margin: EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: mqttService.isConnected ? Color(0xFF48BB78) : Color(0xFFE53E3E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              mqttService.isConnected ? Icons.wifi : Icons.wifi_off,
                              key: ValueKey(mqttService.isConnected),
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          onPressed: () {
                            if (!mqttService.isConnected) {
                              mqttService.connect();
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(50),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 242, 0, 0).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white70,
                          labelStyle: TextStyle(fontWeight: FontWeight.w600),
                          tabs: [
                            Tab(text: 'Dashboard'),
                            Tab(text: 'Riwayat'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            body: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDashboardTab(),
                    _buildClassificationLogTab(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return Consumer3<ApiService, MqttService, SensorDataService>(
      builder: (context, apiService, mqttService, sensorService, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.transparent,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Connection Status
                _buildAnimatedCard(
                  child: _buildConnectionStatus(context, apiService, mqttService),
                  delay: 0,
                ),
                const SizedBox(height: 16),
                
                // Data Source Status
                _buildAnimatedCard(
                  child: _buildDataSourceStatus(context, sensorService),
                  delay: 100,
                ),
                const SizedBox(height: 16),
                
                // Current Waste Info
                _buildAnimatedCard(
                  child: _buildCurrentWasteInfo(sensorService),
                  delay: 200,
                ),
                const SizedBox(height: 16),
                
                // Sensor Status Grid
                _buildAnimatedCard(
                  child: _buildSensorGrid(sensorService),
                  delay: 300,
                ),
                const SizedBox(height: 16),
                
                // Real-time Charts
                _buildAnimatedCard(
                  child: _buildChartsSection(sensorService),
                  delay: 400,
                ),
                const SizedBox(height: 16),
                
                // Control Buttons
                _buildAnimatedCard(
                  child: _buildControlButtons(context, apiService, mqttService, sensorService),
                  delay: 500,
                ),
                const SizedBox(height: 16),
                
                // Notifications
                _buildAnimatedCard(
                  child: _buildNotifications(sensorService),
                  delay: 600,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildClassificationLogTab() {
    return Consumer<SensorDataService>(
      builder: (context, sensorService, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: _buildClassificationLog(sensorService),
        );
      },
    );
  }

  Widget _buildAnimatedCard({required Widget child, required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Transform.scale(
            scale: 0.8 + (0.2 * value),
            child: Transform.rotate(
              angle: (1 - value) * 0.1,
              child: Opacity(
                opacity: value,
                child: _buildLiquidGlassCard(child: child!),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildLiquidGlassCard({required Widget child}) {
    return LiquidGlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(16),
      child: child,
    );
  }


  Widget _buildConnectionStatus(
    BuildContext context, 
    ApiService apiService, 
    MqttService mqttService
  ) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.wifi, color: Color(0xFF4299E1), size: 20),
              SizedBox(width: 8),
              Text(
                'Status Koneksi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildConnectionItem(
                  context,
                  'API',
                  apiService.isConnected,
                  apiService.connectionStatus,
                  Icons.api,
                  () => apiService.testConnection(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildConnectionItem(
                  context,
                  'MQTT',
                  mqttService.isConnected,
                  mqttService.connectionStatus,
                  Icons.cloud,
                  () => mqttService.connect(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionItem(
    BuildContext context,
    String title,
    bool isConnected,
    String status,
    IconData icon,
    VoidCallback onTap,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: isConnected ? null : onTap,
        child: LiquidGlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  isConnected ? Icons.check_circle : icon,
                  key: ValueKey(isConnected),
                  color: isConnected ? Color(0xFF48BB78) : Color(0xFFE53E3E),
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isConnected ? Color(0xFF2F855A) : Color(0xFFC53030),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isConnected ? 'Terhubung' : 'Terputus',
                style: TextStyle(
                  fontSize: 12,
                  color: isConnected ? Color(0xFF38A169) : Color(0xFFE53E3E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataSourceStatus(BuildContext context, SensorDataService sensorService) {
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sumber Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              if (sensorService.isDataStale)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Data Lama',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.orange[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildDataSourceChip(context, 'API', sensorService.useApiData),
              SizedBox(width: 8),
              _buildDataSourceChip(context, 'MQTT', sensorService.useMqttData),
              SizedBox(width: 8),
              _buildDataSourceChip(context, 'Simulasi', sensorService.useSimulatedData),
            ],
          ),
          if (sensorService.lastDataUpdate != null) ...[
            SizedBox(height: 8),
            Text(
              'Update terakhir: ${_formatLastUpdate(sensorService.lastDataUpdate!)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDataSourceChip(BuildContext context, String label, bool isActive) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive 
          ? (isDarkMode ? Colors.green[800]?.withValues(alpha: 0.3) : Colors.green[100])
          : (isDarkMode ? Colors.grey[800] : Colors.grey[200]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: isActive 
            ? (isDarkMode ? Colors.green[300] : Colors.green[800])
            : (isDarkMode ? Colors.grey[400] : Colors.grey[600]),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatLastUpdate(DateTime lastUpdate) {
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);
    
    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} detik lalu';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit lalu';
    } else {
      return '${difference.inHours} jam lalu';
    }
  }

  Widget _buildCurrentWasteInfo(SensorDataService sensorService) {
    Color typeColor;
    IconData typeIcon;
    
    switch (sensorService.currentWasteType) {
      case WasteType.organic:
        typeColor = Colors.green;
        typeIcon = Icons.eco;
        break;
      case WasteType.inorganic:
        typeColor = Colors.blue;
        typeIcon = Icons.recycling;
        break;
      case WasteType.hazardous:
        typeColor = Colors.red;
        typeIcon = Icons.warning;
        break;
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(typeIcon, color: Colors.white, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Klasifikasi Saat Ini',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      sensorService.currentWasteTypeString,
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Berat Sampah',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${sensorService.currentWeight.toStringAsFixed(2)} kg',
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Sensor',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      sensorService.sensorStatus,
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      );
  }

  Widget _buildSensorGrid(SensorDataService sensorService) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Data Sensor Real-Time',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300, // Meningkatkan height untuk 3 sensor
            child: GridView.count(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1, // Mengurangi aspect ratio agar lebih tinggi
              children: [
              _buildSensorCard(
                'Gas (MQ-135)',
                '${sensorService.gasLevel.toStringAsFixed(1)} ppm',
                Icons.air,
                Colors.orange,
                sensorService.gasLevel > 300 ? 'Tinggi' : 'Normal',
              ),
              _buildSensorCard(
                'Kelembaban',
                '${sensorService.moistureLevel.toStringAsFixed(1)}%',
                Icons.water_drop,
                Colors.blue,
                sensorService.moistureLevel > 70 ? 'Basah' : 'Kering',
              ),
              _buildSensorCard(
                'Suhu',
                '${sensorService.temperature.toStringAsFixed(1)}°C',
                Icons.thermostat,
                Colors.green,
                'Normal',
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorCard(String title, String value, IconData icon, Color color, String status) {
    return LiquidGlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 8,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection(SensorDataService sensorService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Grafik Real-Time',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Berat Sampah (kg)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: true),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  spots: sensorService.weightHistory
                      .asMap()
                      .entries
                      .map((entry) => FlSpot(
                            entry.key.toDouble(),
                            entry.value.value,
                          ))
                      .toList(),
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 3,
                  dotData: FlDotData(show: false),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(BuildContext context, ApiService apiService, MqttService mqttService, SensorDataService sensorService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kontrol Manual',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: LiquidGlassButton(
                text: 'Reset',
                icon: Icons.refresh,
                onPressed: () {
                  sensorService.resetClassification();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Klasifikasi direset')),
                  );
                },
                backgroundColor: Colors.white.withOpacity(0.2),
                textColor: Colors.black,
                borderRadius: 12,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: LiquidGlassButton(
                text: 'Refresh',
                icon: Icons.sync,
                onPressed: () async {
                  await sensorService.refreshData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Data diperbarui')),
                    );
                  }
                },
                backgroundColor: Colors.white.withOpacity(0.2),
                textColor: Colors.black,
                borderRadius: 12,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: LiquidGlassButton(
                text: 'Klasifikasi',
                icon: Icons.auto_awesome,
                onPressed: () async {
                  await sensorService.requestClassification();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Klasifikasi diminta')),
                    );
                  }
                },
                backgroundColor: Colors.white.withOpacity(0.2),
                textColor: Colors.black,
                borderRadius: 12,
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotifications(SensorDataService sensorService) {
    List<Widget> notifications = [];


    if (sensorService.moistureLevel > 80) {
      notifications.add(
        Card(
          color: Colors.blue[50],
          child: ListTile(
            leading: Icon(Icons.water_drop, color: Colors.blue),
            title: Text(
              'Sampah Basah Terdeteksi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            subtitle: Text('Kelembaban tinggi: ${sensorService.moistureLevel.toStringAsFixed(1)}%'),
          ),
        ),
      );
    }

    if (notifications.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        ...notifications,
      ],
    );
  }

  Widget _buildClassificationLog(SensorDataService sensorService) {
    final classifications = sensorService.classificationHistory.reversed.toList();
    
    if (classifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Colors.grey[300],
            ),
            SizedBox(height: 16),
            Text(
              'Belum ada riwayat klasifikasi',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Klasifikasi akan muncul setelah sampah terdeteksi',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: classifications.length,
      itemBuilder: (context, index) {
        final classification = classifications[index];
        return _buildClassificationCard(classification);
      },
    );
  }

  Widget _buildClassificationCard(WasteClassification classification) {
    Color typeColor;
    IconData typeIcon;
    
    switch (classification.type) {
      case WasteType.organic:
        typeColor = Colors.green;
        typeIcon = Icons.eco;
        break;
      case WasteType.inorganic:
        typeColor = Colors.blue;
        typeIcon = Icons.recycling;
        break;
      case WasteType.hazardous:
        typeColor = Colors.red;
        typeIcon = Icons.warning;
        break;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
            child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: typeColor.withValues(alpha: 0.1),
          child: Icon(typeIcon, color: typeColor),
        ),
        title: Text(
          classification.typeString,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: typeColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berat: ${classification.weight.toStringAsFixed(2)} kg',
              style: TextStyle(fontSize: 14),
            ),
            Text(
              DateFormat('dd/MM/yyyy HH:mm:ss').format(classification.timestamp),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Detail Sensor:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                _buildSensorDetailRow('Gas (MQ-135)', '${classification.sensorValues['gas']?.toStringAsFixed(1) ?? 'N/A'} ppm'),
                _buildSensorDetailRow('Kelembaban', '${classification.sensorValues['moisture']?.toStringAsFixed(1) ?? 'N/A'}%'),
                _buildSensorDetailRow('Suhu', '${classification.sensorValues['temperature']?.toStringAsFixed(1) ?? 'N/A'}°C'),
                _buildSensorDetailRow('Kelembaban Udara', '${classification.sensorValues['humidity']?.toStringAsFixed(1) ?? 'N/A'}%'),
                SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    classification.typeDescription,
                    style: TextStyle(
                      fontSize: 14,
                      color: typeColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}




