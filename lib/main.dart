import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/splash_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/history_page.dart';
import 'services/mqtt_service.dart';
import 'services/sensor_data_service.dart';
import 'services/api_service.dart';
import 'services/theme_service.dart';

void main() {
  runApp(const WasteClassificationApp());
}

class WasteClassificationApp extends StatelessWidget {
  const WasteClassificationApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => ApiService()),
        ChangeNotifierProvider(create: (_) => MqttService()),
        ChangeNotifierProxyProvider2<ApiService, MqttService, SensorDataService>(
          create: (context) => SensorDataService(),
          update: (context, apiService, mqttService, sensorService) {
            sensorService?.setServices(
              apiService: apiService,
              mqttService: mqttService,
            );
            return sensorService ?? SensorDataService(
              apiService: apiService,
              mqttService: mqttService,
            );
          },
        ),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, child) {
          return MaterialApp(
            title: 'Sistem Klasifikasi Sampah',
            theme: themeService.lightTheme,
            darkTheme: themeService.darkTheme,
            themeMode: themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const SplashPage(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  MainTabViewState createState() => MainTabViewState();
}

class MainTabViewState extends State<MainTabView> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const HistoryPage(),
  ];

  @override
  void initState() {
    super.initState();
    // Pastikan selectedIndex selalu valid
    _selectedIndex = 0;
  }

  void _onItemTapped(int index) {
    // Validasi index sebelum mengubah state
    if (index >= 0 && index < _pages.length) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pastikan selectedIndex selalu valid
    final validIndex = _selectedIndex.clamp(0, _pages.length - 1);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
              Colors.green.shade50,
              Colors.orange.shade50,
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: _pages[validIndex],
      ),
      bottomNavigationBar: _buildLiquidGlassNavBar(validIndex),
    );
  }

  Widget _buildLiquidGlassNavBar(int selectedIndex) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 25,
            offset: Offset(0, 15),
            spreadRadius: -5,
          ),
          BoxShadow(
            color: const Color(0xFF00796B).withValues(alpha: 0.12),
            blurRadius: 30,
            offset: Offset(0, 5),
            spreadRadius: -10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF00796B).withValues(alpha: 0.35),
                  const Color(0xFF00695C).withValues(alpha: 0.30),
                  const Color(0xFF004D40).withValues(alpha: 0.28),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
              border: Border.all(
                color: Colors.transparent,
                width: 0,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard,
                  label: 'Dashboard',
                  index: 0,
                  isSelected: selectedIndex == 0,
                ),
                _buildNavItem(
                  icon: Icons.history_outlined,
                  selectedIcon: Icons.history,
                  label: 'Riwayat',
                  index: 1,
                  isSelected: selectedIndex == 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF26A69A).withValues(alpha: 0.55),
                    const Color(0xFF00796B).withValues(alpha: 0.5),
                    const Color(0xFF004D40).withValues(alpha: 0.45),
                  ],
                  stops: [0.0, 0.5, 1.0],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                  ],
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF00796B).withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: const Color(0xFF004D40).withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: Offset(0, 3),
                    spreadRadius: -5,
                  ),
                ]
              : null,
          border: isSelected ? null : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              child: Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected 
                    ? Colors.white.withValues(alpha: 1.0)
                    : Colors.white.withValues(alpha: 0.7),
                size: isSelected ? 26 : 22,
              ),
            ),
            SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              style: TextStyle(
                fontSize: isSelected ? 12 : 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected 
                    ? Colors.white.withValues(alpha: 1.0)
                    : Colors.white.withValues(alpha: 0.7),
                letterSpacing: isSelected ? 0.5 : 0.0,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}