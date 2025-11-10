import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/tailwind_theme.dart';
import '../widgets/tailwind_widgets.dart';
import '../widgets/liquid_glass_widget.dart';
import 'dashboard_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LiquidGlassBackground(
        backgroundImage: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb',
        opacity: 0.3,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'Sistem Klasifikasi Sampah',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 5,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
            actions: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    margin: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.notifications_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        _showNotificationDialog(context);
                      },
                    ),
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    margin: EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.more_vert,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: () {
                        _showMenuDialog(context);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Liquid Glass Header Card
            Container(
              margin: const EdgeInsets.all(20),
              child: LiquidGlassCard(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                backgroundColor: Colors.transparent, 
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DashboardPage(),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.eco, color: Colors.white, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Selamat Datang!',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Sistem Klasifikasi Sampah dengan IoT',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Monitor dan klasifikasi sampah secara real-time',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        LiquidGlassButton(
                          text: 'Lihat Demo',
                          icon: Icons.visibility,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DashboardPage(),
                              ),
                            );
                          },
                          backgroundColor: Colors.white,
                          textColor: Colors.white,
                          borderRadius: 12,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        SizedBox(width: 12),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white.withOpacity(0.8),
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Features Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.dashboard, color: Color(0xFF4299E1), size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Fitur Utama',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            
            Container(
              height: 200,
              child: PageView(
                children: [
                  _buildFeatureCard(
                    'Dashboard',
                    'Monitor sensor real-time',
                    Icons.dashboard,
                    TailwindTheme.getColor('blue-500'),
                    context,
                  ),
                  _buildFeatureCard(
                    'Klasifikasi',
                    'Klasifikasi sampah otomatis',
                    Icons.auto_awesome,
                    TailwindTheme.getColor('green-500'),
                    context,
                  ),
                  _buildFeatureCard(
                    'Riwayat',
                    'Lihat data historis',
                    Icons.history,
                    TailwindTheme.getColor('orange-500'),
                    context,
                  ),
                ],
              ),
            ),

            const TailwindSpacing(height: 24),

            // Quick Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TailwindText(
                'Aksi Cepat',
                textSize: '2xl',
                textColor: 'gray-900',
                fontWeight: FontWeight.bold,
              ),
            ),
            const TailwindSpacing.h4(),
            
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickAction(
                      'Sensor',
                      Icons.sensors,
                      TailwindTheme.getColor('purple-500'),
                      () => _showFeatureDialog(context, 'Sensor Status'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickAction(
                      'Klasifikasi',
                      Icons.eco,
                      TailwindTheme.getColor('green-500'),
                      () => _showFeatureDialog(context, 'Klasifikasi'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickAction(
                      'Laporan',
                      Icons.analytics,
                      TailwindTheme.getColor('blue-500'),
                      () => _showFeatureDialog(context, 'Laporan'),
                    ),
                  ),
                ],
              ),
            ),

            const TailwindSpacing.h8(),
          ],
        ),
      ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String subtitle, IconData icon, Color color, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: LiquidGlassCard(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        backgroundColor: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showFeatureDialog(context, title),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: color.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                icon,
                size: 36,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 5,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return LiquidGlassCard(
      padding: const EdgeInsets.symmetric(vertical: 20),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: Colors.white,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: Icon(
            Icons.notifications,
            color: TailwindTheme.getColor('purple-600'),
            size: 32,
          ),
          title: TailwindText(
            'Notifikasi',
            textSize: 'xl',
            textColor: 'gray-900',
            fontWeight: FontWeight.bold,
          ),
          content: TailwindText(
            'Tidak ada notifikasi baru saat ini.',
            textSize: 'base',
            textColor: 'gray-600',
          ),
          actions: [
            TailwindButton(
              text: 'OK',
              bgColor: 'purple-600',
              textColor: 'white',
              borderRadius: 'lg',
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TailwindButton(
              text: 'Settings',
              bgColor: 'gray-100',
              textColor: 'gray-700',
              borderRadius: 'lg',
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: TailwindText(
                      'Pengaturan notifikasi',
                      textColor: 'white',
                    ),
                    backgroundColor: TailwindTheme.getColor('purple-600'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showMenuDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.search, color: Colors.deepPurple),
                title: Text('Search'),
                onTap: () {
                  Navigator.pop(context);
                  _showFeatureDialog(context, 'Search');
                },
              ),
              ListTile(
                leading: Icon(Icons.refresh, color: Colors.deepPurple),
                title: Text('Refresh'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Halaman di-refresh!')),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.share, color: Colors.deepPurple),
                title: Text('Share App'),
                onTap: () {
                  Navigator.pop(context);
                  _showFeatureDialog(context, 'Share');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFeatureDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(Icons.info_outline, color: Colors.deepPurple),
          title: Text(feature),
          content: Text('Fitur $feature akan segera tersedia!'),
          actions: [
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
