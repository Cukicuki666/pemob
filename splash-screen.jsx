// Splash Screen Component untuk v0
import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'framer-motion';

export default function SplashScreen({ onComplete }) {
  const [currentStep, setCurrentStep] = useState(0);
  const [showContent, setShowContent] = useState(false);

  useEffect(() => {
    const timer = setTimeout(() => {
      setShowContent(true);
    }, 500);

    const progressTimer = setInterval(() => {
      setCurrentStep(prev => {
        if (prev >= 3) {
          clearInterval(progressTimer);
          setTimeout(() => onComplete(), 1000);
          return prev;
        }
        return prev + 1;
      });
    }, 1000);

    return () => {
      clearTimeout(timer);
      clearInterval(progressTimer);
    };
  }, [onComplete]);

  return (
    <div className="min-h-screen bg-gradient-to-br from-green-400 via-green-500 to-green-700 flex flex-col items-center justify-center relative overflow-hidden">
      {/* Background Animation */}
      <div className="absolute inset-0">
        <div className="absolute top-1/4 left-1/4 w-32 h-32 bg-white/10 rounded-full animate-pulse"></div>
        <div className="absolute top-3/4 right-1/4 w-24 h-24 bg-white/10 rounded-full animate-pulse delay-1000"></div>
        <div className="absolute bottom-1/4 left-1/3 w-16 h-16 bg-white/10 rounded-full animate-pulse delay-2000"></div>
      </div>

      <AnimatePresence>
        {showContent && (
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
              transition={{ 
                duration: 3, 
                repeat: Infinity, 
                ease: "easeInOut" 
              }}
              className="mb-8"
            >
              <div className="w-32 h-32 bg-white/20 backdrop-blur-sm rounded-3xl flex items-center justify-center mx-auto shadow-2xl border border-white/30">
                <motion.div
                  animate={{ rotate: [0, 10, -10, 0] }}
                  transition={{ 
                    duration: 2, 
                    repeat: Infinity, 
                    ease: "easeInOut" 
                  }}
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

            {/* Loading Progress */}
            <motion.div
              initial={{ y: 20, opacity: 0 }}
              animate={{ y: 0, opacity: 1 }}
              transition={{ delay: 0.6, duration: 0.8 }}
              className="mt-12 space-y-4"
            >
              <div className="flex justify-center space-x-2">
                {[0, 1, 2, 3].map((step) => (
                  <motion.div
                    key={step}
                    className={`w-3 h-3 rounded-full ${
                      step <= currentStep ? 'bg-white' : 'bg-white/30'
                    }`}
                    animate={{ scale: step === currentStep ? 1.2 : 1 }}
                    transition={{ duration: 0.3 }}
                  />
                ))}
              </div>
              
              <div className="w-64 h-2 bg-white/20 rounded-full mx-auto overflow-hidden">
                <motion.div
                  className="h-full bg-white rounded-full"
                  initial={{ width: 0 }}
                  animate={{ width: `${((currentStep + 1) / 4) * 100}%` }}
                  transition={{ duration: 0.5 }}
                />
              </div>
              
              <p className="text-white/80 text-sm">
                {currentStep === 0 && "Menginisialisasi sistem..."}
                {currentStep === 1 && "Menghubungkan sensor..."}
                {currentStep === 2 && "Memuat data..."}
                {currentStep === 3 && "Siap digunakan!"}
              </p>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>

      {/* Swipe Up Indicator */}
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ delay: 2, duration: 0.8 }}
        className="absolute bottom-8 left-1/2 transform -translate-x-1/2 text-center"
      >
        <motion.div
          animate={{ y: [0, -10, 0] }}
          transition={{ 
            duration: 2, 
            repeat: Infinity, 
            ease: "easeInOut" 
          }}
          className="text-white/60"
        >
          <div className="text-4xl mb-2">👆</div>
          <p className="text-sm">Swipe Up untuk Memulai</p>
        </motion.div>
      </motion.div>
    </div>
  );
}


