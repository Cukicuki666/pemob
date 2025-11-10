# Instruksi untuk v0 by Vercel - Sistem Klasifikasi Sampah

## Cara Menggunakan di v0:

### 1. **Komponen Utama (main-app.jsx)**
Copy dan paste komponen `main-app.jsx` ke v0. Ini adalah komponen utama yang menggabungkan semua fitur.

### 2. **Dependencies yang Diperlukan**
Pastikan untuk menambahkan dependencies berikut di v0:

```json
{
  "framer-motion": "^10.16.4",
  "recharts": "^2.8.0",
  "lucide-react": "^0.292.0"
}
```

### 3. **Komponen UI yang Diperlukan**
v0 akan otomatis mengimpor komponen UI berikut:
- `@/components/ui/card`
- `@/components/ui/badge`
- `@/components/ui/button`
- `@/components/ui/tabs`
- `@/components/ui/progress`

### 4. **Fitur yang Tersedia**

#### **Splash Screen:**
- Animasi loading dengan progress bar
- Karakter pembersih yang bergerak
- Transisi smooth ke halaman utama
- Indikator swipe up

#### **Dashboard:**
- **Glassmorphism Design**: Efek kaca transparan modern
- **Real-time Data**: Data sensor yang update otomatis
- **Connection Status**: Status koneksi API dan MQTT
- **Waste Classification**: Klasifikasi sampah dengan confidence
- **Sensor Cards**: Kartu data sensor dengan status
- **Charts**: Grafik real-time menggunakan Recharts
- **Control Buttons**: Tombol kontrol manual
- **Notifications**: Notifikasi untuk sampah berbahaya

#### **Navigation:**
- **Liquid Glass Effect**: Efek kaca cair yang smooth
- **Animated Transitions**: Animasi transisi antar halaman
- **Floating Particles**: Efek partikel mengambang

### 5. **Customization**

#### **Warna:**
- Primary: Green gradient (sesuai tema lingkungan)
- Secondary: Blue/Purple accents
- Glass: White dengan transparansi

#### **Animasi:**
- Framer Motion untuk animasi smooth
- Hover effects pada semua interaktif elements
- Loading animations yang engaging

#### **Responsive:**
- Mobile-first design
- Grid layout yang adaptif
- Touch-friendly interactions

### 6. **Data Simulation**
Aplikasi menggunakan data simulasi yang update setiap 2 detik untuk:
- Gas sensor (MQ-135)
- Moisture sensor
- Temperature sensor
- Weight sensor
- Metal detection

### 7. **Tips untuk v0:**
1. **Copy semua file** ke v0 dalam urutan yang benar
2. **Install dependencies** yang diperlukan
3. **Test responsiveness** di berbagai ukuran layar
4. **Customize colors** sesuai kebutuhan
5. **Add real data** jika diperlukan

### 8. **Struktur File:**
```
main-app.jsx          # Komponen utama
splash-screen.jsx     # Splash screen
dashboard-page.jsx    # Dashboard (sudah dibuat)
navigation-bar.jsx    # Navigation bar
```

### 9. **Fitur Tambahan yang Bisa Ditambahkan:**
- Dark mode toggle
- Settings page
- Data export
- Real-time notifications
- Offline mode
- Multi-language support

## Hasil Akhir:
Aplikasi mobile yang modern dengan:
- ✅ Glassmorphism UI design
- ✅ Real-time data simulation
- ✅ Smooth animations
- ✅ Responsive layout
- ✅ IoT-themed interface
- ✅ Professional appearance

**Ready to use di v0 by Vercel!** 🚀


