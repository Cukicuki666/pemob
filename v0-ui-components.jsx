// Dashboard Page - Sistem Klasifikasi Sampah
import React, { useState, useEffect } from 'react';
import { 
  Card, 
  CardContent, 
  CardHeader, 
  CardTitle 
} from "@/components/ui/card";
import { 
  Badge 
} from "@/components/ui/badge";
import { 
  Button 
} from "@/components/ui/button";
import { 
  Tabs, 
  TabsContent, 
  TabsList, 
  TabsTrigger 
} from "@/components/ui/tabs";
import { 
  Progress 
} from "@/components/ui/progress";
import { 
  LineChart, 
  Line, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  ResponsiveContainer 
} from 'recharts';

// Glassmorphism Card Component
const GlassCard = ({ children, className = "" }) => (
  <Card className={`backdrop-blur-md bg-white/20 border-white/30 shadow-xl ${className}`}>
    {children}
  </Card>
);

// Sensor Data Card
const SensorCard = ({ title, value, icon, color, status, unit }) => (
  <GlassCard className="p-4">
    <div className="flex items-center justify-between mb-2">
      <div className={`p-2 rounded-lg bg-${color}-100/50`}>
        {icon}
      </div>
      <Badge variant="secondary" className="text-xs">
        {status}
      </Badge>
    </div>
    <h3 className="text-sm font-medium text-gray-600 mb-1">{title}</h3>
    <p className="text-2xl font-bold text-gray-800">
      {value} {unit}
    </p>
  </GlassCard>
);

// Connection Status Component
const ConnectionStatus = ({ isConnected, type, onRetry }) => (
  <div className={`p-3 rounded-lg border-2 ${
    isConnected 
      ? 'bg-green-50 border-green-200' 
      : 'bg-red-50 border-red-200'
  }`}>
    <div className="flex items-center justify-between">
      <div className="flex items-center space-x-2">
        <div className={`w-3 h-3 rounded-full ${
          isConnected ? 'bg-green-500' : 'bg-red-500'
        }`} />
        <span className="font-medium">{type}</span>
      </div>
      {!isConnected && (
        <Button size="sm" variant="outline" onClick={onRetry}>
          Retry
        </Button>
      )}
    </div>
    <p className="text-sm text-gray-600 mt-1">
      {isConnected ? 'Connected' : 'Disconnected'}
    </p>
  </div>
);

// Waste Classification Card
const WasteClassificationCard = ({ wasteType, weight, confidence }) => {
  const getTypeColor = (type) => {
    switch(type) {
      case 'organic': return 'green';
      case 'inorganic': return 'blue';
      case 'hazardous': return 'red';
      default: return 'gray';
    }
  };

  const getTypeIcon = (type) => {
    switch(type) {
      case 'organic': return '🌱';
      case 'inorganic': return '♻️';
      case 'hazardous': return '⚠️';
      default: return '📦';
    }
  };

  const color = getTypeColor(wasteType);
  const icon = getTypeIcon(wasteType);

  return (
    <GlassCard className={`bg-gradient-to-br from-${color}-400/20 to-${color}-600/20 border-${color}-200`}>
      <div className="flex items-center space-x-4">
        <div className="text-4xl">{icon}</div>
        <div className="flex-1">
          <h3 className="text-sm text-gray-600 mb-1">Klasifikasi Saat Ini</h3>
          <p className="text-2xl font-bold capitalize">{wasteType}</p>
          <div className="flex items-center space-x-4 mt-2">
            <div>
              <p className="text-xs text-gray-600">Berat Sampah</p>
              <p className="font-semibold">{weight} kg</p>
            </div>
            <div>
              <p className="text-xs text-gray-600">Confidence</p>
              <p className="font-semibold">{(confidence * 100).toFixed(1)}%</p>
            </div>
          </div>
        </div>
      </div>
    </GlassCard>
  );
};

// Main Dashboard Component
export default function DashboardPage() {
  const [sensorData, setSensorData] = useState({
    gas: 245.5,
    moisture: 65.2,
    temperature: 28.3,
    weight: 1.2,
    metalDetected: false
  });

  const [wasteType, setWasteType] = useState('organic');
  const [confidence, setConfidence] = useState(0.87);
  const [apiConnected, setApiConnected] = useState(true);
  const [mqttConnected, setMqttConnected] = useState(false);

  // Simulate real-time data updates
  useEffect(() => {
    const interval = setInterval(() => {
      setSensorData(prev => ({
        gas: prev.gas + (Math.random() - 0.5) * 10,
        moisture: Math.max(0, Math.min(100, prev.moisture + (Math.random() - 0.5) * 5)),
        temperature: prev.temperature + (Math.random() - 0.5) * 2,
        weight: Math.max(0, prev.weight + (Math.random() - 0.5) * 0.1),
        metalDetected: Math.random() < 0.1
      }));
    }, 2000);

    return () => clearInterval(interval);
  }, []);

  const chartData = [
    { time: '00:00', weight: 0.8 },
    { time: '01:00', weight: 1.1 },
    { time: '02:00', weight: 0.9 },
    { time: '03:00', weight: 1.3 },
    { time: '04:00', weight: 1.0 },
    { time: '05:00', weight: 1.2 },
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-purple-50 to-green-50">
      {/* Header */}
      <div className="bg-white/80 backdrop-blur-md border-b border-white/30 sticky top-0 z-10">
        <div className="container mx-auto px-4 py-4">
          <div className="flex items-center justify-between">
            <h1 className="text-2xl font-bold text-gray-800">
              Sistem Klasifikasi Sampah
            </h1>
            <div className="flex items-center space-x-2">
              <div className={`w-2 h-2 rounded-full ${
                apiConnected ? 'bg-green-500' : 'bg-red-500'
              }`} />
              <span className="text-sm text-gray-600">API</span>
              <div className={`w-2 h-2 rounded-full ${
                mqttConnected ? 'bg-green-500' : 'bg-red-500'
              }`} />
              <span className="text-sm text-gray-600">MQTT</span>
            </div>
          </div>
        </div>
      </div>

      <div className="container mx-auto px-4 py-6">
        <Tabs defaultValue="dashboard" className="space-y-6">
          <TabsList className="grid w-full grid-cols-2">
            <TabsTrigger value="dashboard">Dashboard</TabsTrigger>
            <TabsTrigger value="history">Log Klasifikasi</TabsTrigger>
          </TabsList>

          <TabsContent value="dashboard" className="space-y-6">
            {/* Connection Status */}
            <GlassCard>
              <CardHeader>
                <CardTitle className="text-lg">Status Koneksi</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <ConnectionStatus 
                    isConnected={apiConnected}
                    type="API"
                    onRetry={() => setApiConnected(true)}
                  />
                  <ConnectionStatus 
                    isConnected={mqttConnected}
                    type="MQTT"
                    onRetry={() => setMqttConnected(true)}
                  />
                </div>
              </CardContent>
            </GlassCard>

            {/* Current Waste Classification */}
            <WasteClassificationCard 
              wasteType={wasteType}
              weight={sensorData.weight}
              confidence={confidence}
            />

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

            {/* Real-time Chart */}
            <GlassCard>
              <CardHeader>
                <CardTitle className="text-lg">Grafik Berat Sampah</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="h-64">
                  <ResponsiveContainer width="100%" height="100%">
                    <LineChart data={chartData}>
                      <CartesianGrid strokeDasharray="3 3" />
                      <XAxis dataKey="time" />
                      <YAxis />
                      <Tooltip />
                      <Line 
                        type="monotone" 
                        dataKey="weight" 
                        stroke="#10b981" 
                        strokeWidth={3}
                        dot={false}
                      />
                    </LineChart>
                  </ResponsiveContainer>
                </div>
              </CardContent>
            </GlassCard>

            {/* Control Buttons */}
            <div>
              <h2 className="text-xl font-bold text-gray-800 mb-4">
                Kontrol Manual
              </h2>
              <div className="flex flex-wrap gap-3">
                <Button variant="outline" className="flex items-center space-x-2">
                  <span>🔄</span>
                  <span>Reset</span>
                </Button>
                <Button variant="outline" className="flex items-center space-x-2">
                  <span>🔄</span>
                  <span>Refresh</span>
                </Button>
                <Button className="flex items-center space-x-2">
                  <span>✨</span>
                  <span>Klasifikasi</span>
                </Button>
              </div>
            </div>

            {/* Notifications */}
            {wasteType === 'hazardous' && (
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
          </TabsContent>

          <TabsContent value="history" className="space-y-4">
            <GlassCard>
              <CardHeader>
                <CardTitle className="text-lg">Riwayat Klasifikasi</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="space-y-4">
                  {/* Sample History Items */}
                  <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/50">
                    <div className="text-2xl">🌱</div>
                    <div className="flex-1">
                      <h3 className="font-semibold">Organik</h3>
                      <p className="text-sm text-gray-600">
                        Berat: 1.2 kg • 15/12/2024 14:30:25
                      </p>
                    </div>
                    <Badge variant="secondary">87%</Badge>
                  </div>
                  
                  <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/50">
                    <div className="text-2xl">♻️</div>
                    <div className="flex-1">
                      <h3 className="font-semibold">Anorganik</h3>
                      <p className="text-sm text-gray-600">
                        Berat: 0.8 kg • 15/12/2024 13:45:12
                      </p>
                    </div>
                    <Badge variant="secondary">92%</Badge>
                  </div>
                  
                  <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/50">
                    <div className="text-2xl">⚠️</div>
                    <div className="flex-1">
                      <h3 className="font-semibold">B3 (Berbahaya)</h3>
                      <p className="text-sm text-gray-600">
                        Berat: 0.5 kg • 15/12/2024 12:20:45
                      </p>
                    </div>
                    <Badge variant="destructive">95%</Badge>
                  </div>
                </div>
              </CardContent>
            </GlassCard>
          </TabsContent>
        </Tabs>
      </div>
    </div>
  );
}


