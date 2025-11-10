// Main App Component untuk v0 - Sistem Klasifikasi Sampah
import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import SplashScreen from './splash-screen';
import DashboardPage from './dashboard-page';
import LiquidGlassNavBar from './navigation-bar';

export default function WasteClassificationApp() {
  const [currentPage, setCurrentPage] = useState('splash');
  const [activeTab, setActiveTab] = useState('dashboard');

  const handleSplashComplete = () => {
    setCurrentPage('main');
  };

  const handleTabChange = (tab) => {
    setActiveTab(tab);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-purple-50 to-green-50">
      <AnimatePresence mode="wait">
        {currentPage === 'splash' && (
          <motion.div
            key="splash"
            initial={{ opacity: 1 }}
            exit={{ opacity: 0, scale: 0.9 }}
            transition={{ duration: 0.5 }}
          >
            <SplashScreen onComplete={handleSplashComplete} />
          </motion.div>
        )}

        {currentPage === 'main' && (
          <motion.div
            key="main"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.6, ease: "easeOut" }}
            className="relative"
          >
            {/* Main Content */}
            <div className="pb-20">
              {activeTab === 'dashboard' && <DashboardPage />}
              {activeTab === 'history' && (
                <div className="min-h-screen flex items-center justify-center">
                  <div className="text-center">
                    <h2 className="text-2xl font-bold text-gray-800 mb-4">
                      Riwayat Klasifikasi
                    </h2>
                    <p className="text-gray-600">
                      Halaman riwayat akan ditampilkan di sini
                    </p>
                  </div>
                </div>
              )}
            </div>

            {/* Navigation Bar */}
            <LiquidGlassNavBar 
              activeTab={activeTab} 
              onTabChange={handleTabChange} 
            />
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}


