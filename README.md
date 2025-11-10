# Sistem Klasifikasi Sampah

Aplikasi mobile untuk sistem klasifikasi sampah otomatis menggunakan sensor IoT dengan monitoring real-time, dashboard interaktif, dan koneksi MQTT.

## Fitur Utama

### 📊 **Dashboard (Tampilan Utama)**
- **Header Status**: Menampilkan status koneksi MQTT broker real-time
- **Ringkasan Data**: Berat sampah, jenis klasifikasi, dan status sensor
- **Monitoring Real-time**: Data sensor (MQ-135, Soil Moisture, Metal Detector, Suhu/Kelembaban)
- **Grafik Live**: Visualisasi data sensor dengan chart interaktif
- **Notifikasi Cerdas**: Alert otomatis untuk sampah B3 dan kondisi berbahaya
- **Kontrol Manual**: Tombol reset dan kalibrasi sensor

### 🔬 **Sensor Detail**
- **Load Cell**: Monitoring berat sampah dengan akurasi tinggi (0.001 kg)
- **MQ-135**: Deteksi gas untuk identifikasi sampah B3 (ppm)
- **Soil Moisture**: Sensor kelembaban untuk klasifikasi organik (%)
- **Metal Detector**: Deteksi logam dengan jarak 2-5 cm
- **Environmental**: Suhu dan kelembaban lingkungan
- **Grafik Historis**: Chart real-time untuk setiap sensor
- **Kalibrasi Individual**: Kalibrasi manual untuk setiap sensor

### 📈 **History & Analytics**
- **Log Klasifikasi**: Riwayat lengkap dengan timestamp dan detail sensor
- **Statistik Komprehensif**: Pie chart distribusi jenis sampah
- **Analisis Trend**: Grafik berat dan frekuensi klasifikasi
- **Filter Periode**: Data harian, mingguan, dan bulanan
- **Export Data**: Kemampuan ekspor data untuk analisis lanjutan

### ⚙️ **Settings & Configuration**
- **MQTT Configuration**: Setup broker, port, dan test koneksi
- **Threshold Sensor**: Pengaturan ambang batas untuk setiap sensor
- **Kalibrasi Sistem**: Kalibrasi individual dan reset semua sensor
- **Notifikasi**: Pengaturan alert suara dan push notification
- **Klasifikasi Otomatis**: Toggle untuk mode otomatis/manual

## Teknologi yang Digunakan

- **Framework**: Flutter
- **Language**: Dart
- **Design**: Material Design 3 (Android style)
- **Icons**: Material Icons
- **Communication**: MQTT Protocol untuk IoT
- **Charts**: FL Chart untuk visualisasi data
- **Storage**: SharedPreferences untuk pengaturan
- **State Management**: Provider pattern
- **Architecture**: Clean separation dengan service layer

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8  # Untuk beberapa icon tambahan
  http: ^1.1.0
  shared_preferences: ^2.2.2
  font_awesome_flutter: ^10.6.0
  lottie: ^2.7.0
  mqtt_client: ^10.0.0     # Untuk komunikasi MQTT
  fl_chart: ^0.65.0        # Untuk grafik dan chart
  intl: ^0.19.0           # Untuk format tanggal
  provider: ^6.1.1        # Untuk state management
```

## Cara Menjalankan

### Prerequisites
- Flutter SDK terinstall
- IDE (VS Code/Android Studio)
- Device/Emulator untuk testing
- MQTT Broker (atau gunakan public broker untuk testing)
- Hardware sensor (Load Cell, MQ-135, Soil Moisture, Metal Detector)

### Instalasi
1. Clone repository ini
2. Navigate ke folder project:
   ```bash
   cd my_flutter_app
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi:
   ```bash
   # Untuk Android
   flutter run -d android
   
   # Untuk Web
   flutter run -d chrome
   
   # Untuk iOS (requires macOS)
   flutter run -d ios
   ```

## Struktur Project

```
lib/
├── main.dart                    # Entry point aplikasi
├── pages/
│   ├── dashboard_page.dart      # Dashboard utama dengan monitoring
│   ├── sensor_page.dart         # Detail sensor dan kalibrasi
│   ├── history_page.dart        # Riwayat dan analisis data
│   └── settings_page.dart       # Pengaturan sistem
└── services/
    ├── mqtt_service.dart        # Service untuk komunikasi MQTT
    └── sensor_data_service.dart # Service untuk data sensor
```

## Sistem Klasifikasi Sampah

### Jenis Klasifikasi
1. **🌱 Organik**: Sampah yang mudah terurai (kelembaban > 70%)
2. **♻️ Anorganik**: Sampah yang sulit terurai (kelembaban rendah, tidak mengandung logam)
3. **⚠️ B3 (Berbahaya)**: Sampah berbahaya dan beracun (gas > 500ppm atau mengandung logam)

### Sensor yang Digunakan
- **Load Cell**: Mengukur berat sampah dengan akurasi 0.001 kg
- **MQ-135**: Mendeteksi gas berbahaya (NH3, NOx, CO2, dll.)
- **Soil Moisture**: Mengukur tingkat kelembaban sampah
- **Metal Detector**: Mendeteksi keberadaan logam
- **DHT22**: Mengukur suhu dan kelembaban lingkungan

### Algoritma Klasifikasi
```
if (metal_detected || gas_level > 500ppm):
    classification = "B3 (Berbahaya)"
elif (moisture_level > 70%):
    classification = "Organik"
else:
    classification = "Anorganik"
```

## Screenshots

*Screenshots akan ditambahkan setelah aplikasi berjalan*

## Future Enhancements

- [ ] Machine Learning untuk klasifikasi yang lebih akurat
- [ ] Computer Vision untuk identifikasi visual sampah
- [ ] Database cloud untuk sinkronisasi multi-device
- [ ] Notifikasi push untuk alert B3
- [ ] Export data ke CSV/Excel
- [ ] Dashboard web untuk monitoring jarak jauh
- [ ] Integrasi dengan sistem manajemen sampah kota
- [ ] AI-powered waste sorting recommendations

## Kontribusi

1. Fork project ini
2. Buat feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## Lisensi

Distributed under the MIT License. See `LICENSE` for more information.

---

**Made with ❤️ using Flutter**
