// Sistem Klasifikasi Sampah - Ready to use di v0
import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';

// Glassmorphism Card Component
const GlassCard = ({ children, className = "" }) => (
  <div className={`backdrop-blur-md bg-white/20 border border-white/30 shadow-xl rounded-2xl p-6 ${className}`}>
    {children}
  </div>
);

// Sensor Data Card
const SensorCard = ({ title, value, icon, color, status, unit }) => (
  <GlassCard className="p-4">
    <div className="flex items-center justify-between mb-2">
      <div className={`p-2 rounded-lg bg-${color}-100/50`}>
        <span className="text-2xl">{icon}</span>
      </div>
      <span className={`px-2 py-1 rounded-full text-xs font-medium ${
        status === 'Normal' ? 'bg-green-100 text-green-800' :
        status === 'Tinggi' ? 'bg-orange-100 text-orange-800' :
        status === 'Basah' ? 'bg-blue-100 text-blue-800' :
        'bg-gray-100 text-gray-800'
      }`}>
        {status}
      </span>
    </div>
    <h3 className="text-sm font-medium text-gray-600 mb-1">{title}</h3>
    <p className="text-2xl font-bold text-gray-800">
      {value} {unit}
    </p>
  </GlassCard>
);

// Main Component
export default function WasteClassificationApp() {
  const [currentPage, setCurrentPage] = useState('splash');
  const [activeTab, setActiveTab] = useState('dashboard');
  const [sensorData, setSensorData] = useState({
    gas: 245.5,
    moisture: 65.2,
    temperature: 28.3,
    weight: 1.2,
    metalDetected: false
  });

  // Simulate real-time data updates
  useEffect(() => {
    if (currentPage === 'main') {
      const interval = setInterval(() => {
        setSensorData(prev => ({
          gas: Math.max(0, prev.gas + (Math.random() - 0.5) * 10),
          moisture: Math.max(0, Math.min(100, prev.moisture + (Math.random() - 0.5) * 5)),
          temperature: Math.max(0, prev.temperature + (Math.random() - 0.5) * 2),
          weight: Math.max(0, prev.weight + (Math.random() - 0.5) * 0.1),
          metalDetected: Math.random() < 0.1
        }));
      }, 2000);
      return () => clearInterval(interval);
    }
  }, [currentPage]);

  // Splash Screen Component
  const SplashScreen = () => (
    <div className="min-h-screen bg-gradient-to-br from-green-400 via-green-500 to-green-700 flex flex-col items-center justify-center relative overflow-hidden">
      {/* Background Animation */}
      <div className="absolute inset-0">
        <div className="absolute top-1/4 left-1/4 w-32 h-32 bg-white/10 rounded-full animate-pulse"></div>
        <div className="absolute top-3/4 right-1/4 w-24 h-24 bg-white/10 rounded-full animate-pulse delay-1000"></div>
      </div>

      <motion.div
        initial={{ opacity: 0, scale: 0.8 }}
        animate={{ opacity: 1, scale: 1 }}
        transition={{ duration: 0.8, ease: "easeOut" }}
        className="text-center z-10"
      >
        {/* Animated Cleaning Person */}
        <motion.div
          initial={{ y: 20 }}
          animate={{ y: [-10, 10, -10] }}
          transition={{ duration: 3, repeat: Infinity, ease: "easeInOut" }}
          className="mb-8"
        >
          <div className="w-32 h-32 bg-white/20 backdrop-blur-sm rounded-3xl flex items-center justify-center mx-auto shadow-2xl border border-white/30">
            <motion.div
              animate={{ rotate: [0, 10, -10, 0] }}
              transition={{ duration: 2, repeat: Infinity, ease: "easeInOut" }}
              className="text-6xl"
            >
              🧹
            </motion.div>
          </div>
        </motion.div>

        {/* Welcome Text */}
        <motion.div
          initial={{ y: 30, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 0.3, duration: 0.8 }}
          className="space-y-4"
        >
          <h1 className="text-4xl md:text-5xl font-bold text-white tracking-wide">
            Selamat Datang!
          </h1>
          <p className="text-xl md:text-2xl text-white/90 font-medium">
            Sistem Klasifikasi Sampah
          </p>
          <p className="text-lg text-white/80">
            Teknologi IoT untuk Lingkungan Bersih
          </p>
        </motion.div>

        {/* Start Button */}
        <motion.button
          initial={{ y: 20, opacity: 0 }}
          animate={{ y: 0, opacity: 1 }}
          transition={{ delay: 1, duration: 0.8 }}
          onClick={() => setCurrentPage('main')}
          className="mt-12 px-8 py-4 bg-white/20 backdrop-blur-sm border border-white/30 rounded-2xl text-white font-semibold hover:bg-white/30 transition-all duration-300 shadow-xl"
        >
          Mulai Aplikasi
        </motion.button>
      </motion.div>
    </div>
  );

  // Dashboard Component
  const Dashboard = () => (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-purple-50 to-green-50">
      {/* Header */}
      <div className="bg-white/80 backdrop-blur-md border-b border-white/30 sticky top-0 z-10">
        <div className="container mx-auto px-4 py-4">
          <div className="flex items-center justify-between">
            <h1 className="text-2xl font-bold text-gray-800">
              Sistem Klasifikasi Sampah
            </h1>
            <div className="flex items-center space-x-4">
              <div className="flex items-center space-x-2">
                <div className="w-2 h-2 rounded-full bg-green-500"></div>
                <span className="text-sm text-gray-600">API</span>
              </div>
              <div className="flex items-center space-x-2">
                <div className="w-2 h-2 rounded-full bg-orange-500"></div>
                <span className="text-sm text-gray-600">MQTT</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="container mx-auto px-4 py-6 pb-24">
        <div className="space-y-6">
          {/* Current Waste Classification */}
          <GlassCard className="bg-gradient-to-br from-green-400/20 to-green-600/20 border-green-200">
            <div className="flex items-center space-x-4">
              <div className="text-4xl">🌱</div>
              <div className="flex-1">
                <h3 className="text-sm text-gray-600 mb-1">Klasifikasi Saat Ini</h3>
                <p className="text-2xl font-bold">Organik</p>
                <div className="flex items-center space-x-4 mt-2">
                  <div>
                    <p className="text-xs text-gray-600">Berat Sampah</p>
                    <p className="font-semibold">{sensorData.weight.toFixed(2)} kg</p>
                  </div>
                  <div>
                    <p className="text-xs text-gray-600">Confidence</p>
                    <p className="font-semibold">87%</p>
                  </div>
                </div>
              </div>
            </div>
          </GlassCard>

          {/* Sensor Data Grid */}
          <div>
            <h2 className="text-xl font-bold text-gray-800 mb-4">
              Data Sensor Real-Time
            </h2>
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
              <SensorCard
                title="Gas (MQ-135)"
                value={sensorData.gas.toFixed(1)}
                unit="ppm"
                icon="💨"
                color="orange"
                status={sensorData.gas > 300 ? "Tinggi" : "Normal"}
              />
              <SensorCard
                title="Kelembaban"
                value={sensorData.moisture.toFixed(1)}
                unit="%"
                icon="💧"
                color="blue"
                status={sensorData.moisture > 70 ? "Basah" : "Kering"}
              />
              <SensorCard
                title="Logam"
                value={sensorData.metalDetected ? "Terdeteksi" : "Tidak Ada"}
                unit=""
                icon="🔧"
                color={sensorData.metalDetected ? "red" : "gray"}
                status={sensorData.metalDetected ? "Ada" : "Tidak"}
              />
              <SensorCard
                title="Suhu"
                value={sensorData.temperature.toFixed(1)}
                unit="°C"
                icon="🌡️"
                color="green"
                status="Normal"
              />
            </div>
          </div>

          {/* Control Buttons */}
          <div>
            <h2 className="text-xl font-bold text-gray-800 mb-4">
              Kontrol Manual
            </h2>
            <div className="flex flex-wrap gap-3">
              <button className="px-6 py-3 bg-white/20 backdrop-blur-sm border border-white/30 rounded-xl text-gray-700 font-medium hover:bg-white/30 transition-all duration-300 flex items-center space-x-2">
                <span>🔄</span>
                <span>Reset</span>
              </button>
              <button className="px-6 py-3 bg-white/20 backdrop-blur-sm border border-white/30 rounded-xl text-gray-700 font-medium hover:bg-white/30 transition-all duration-300 flex items-center space-x-2">
                <span>🔄</span>
                <span>Refresh</span>
              </button>
              <button className="px-6 py-3 bg-gradient-to-r from-green-500 to-green-600 text-white rounded-xl font-medium hover:from-green-600 hover:to-green-700 transition-all duration-300 flex items-center space-x-2 shadow-lg">
                <span>✨</span>
                <span>Klasifikasi</span>
              </button>
            </div>
          </div>

          {/* Notifications */}
          {sensorData.metalDetected && (
            <GlassCard className="border-red-200 bg-red-50/50">
              <div className="flex items-center space-x-3 p-4">
                <div className="text-2xl">⚠️</div>
                <div>
                  <h3 className="font-bold text-red-800">
                    Sampah Berbahaya Terdeteksi!
                  </h3>
                  <p className="text-red-600">
                    Sampah B3 memerlukan penanganan khusus
                  </p>
                </div>
              </div>
            </GlassCard>
          )}
        </div>
      </div>

      {/* Navigation Bar */}
      <motion.div
        initial={{ y: 100, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ duration: 0.8, ease: "easeOut" }}
        className="fixed bottom-4 left-4 right-4 z-50"
      >
        <div className="backdrop-blur-xl bg-white/20 border border-white/30 rounded-3xl shadow-2xl overflow-hidden">
          <div className="flex items-center justify-around py-3 px-4">
            <button
              onClick={() => setActiveTab('dashboard')}
              className={`flex flex-col items-center space-y-1 p-3 rounded-2xl transition-all duration-300 ${
                activeTab === 'dashboard' 
                  ? 'bg-white/40 backdrop-blur-sm shadow-lg' 
                  : 'bg-transparent'
              }`}
            >
              <span className="text-2xl">{activeTab === 'dashboard' ? '📈' : '📊'}</span>
              <span className={`text-xs font-medium ${
                activeTab === 'dashboard' ? 'text-purple-700' : 'text-gray-500'
              }`}>
                Dashboard
              </span>
            </button>
            <button
              onClick={() => setActiveTab('history')}
              className={`flex flex-col items-center space-y-1 p-3 rounded-2xl transition-all duration-300 ${
                activeTab === 'history' 
                  ? 'bg-white/40 backdrop-blur-sm shadow-lg' 
                  : 'bg-transparent'
              }`}
            >
              <span className="text-2xl">{activeTab === 'history' ? '📚' : '📋'}</span>
              <span className={`text-xs font-medium ${
                activeTab === 'history' ? 'text-purple-700' : 'text-gray-500'
              }`}>
                History
              </span>
            </button>
          </div>
        </div>
      </motion.div>
    </div>
  );

  return (
    <div className="min-h-screen">
      <AnimatePresence mode="wait">
        {currentPage === 'splash' && (
          <motion.div
            key="splash"
            initial={{ opacity: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            transition={{ duration: 0.5 }}
          >
            <SplashScreen />
          </motion.div>
        )}

        {currentPage === 'main' && (
          <motion.div
            key="main"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.6, ease: "easeOut" }}
          >
            {activeTab === 'dashboard' && <Dashboard />}
            {activeTab === 'history' && (
              <div className="min-h-screen bg-gradient-to-br from-blue-50 via-purple-50 to-green-50 flex items-center justify-center">
                <GlassCard className="text-center">
                  <h2 className="text-2xl font-bold text-gray-800 mb-4">
                    Riwayat Klasifikasi
                  </h2>
                  <p className="text-gray-600">
                    Halaman riwayat akan ditampilkan di sini
                  </p>
                </GlassCard>
              </div>
            )}
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}


