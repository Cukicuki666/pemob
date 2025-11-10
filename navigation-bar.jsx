// Liquid Glass Navigation Bar untuk v0
import React from 'react';
import { motion } from 'framer-motion';

const NavItem = ({ icon, selectedIcon, label, isSelected, onClick }) => (
  <motion.button
    onClick={onClick}
    className="relative flex flex-col items-center justify-center p-3 rounded-2xl transition-all duration-300"
    whileHover={{ scale: 1.05 }}
    whileTap={{ scale: 0.95 }}
  >
    <motion.div
      className={`absolute inset-0 rounded-2xl ${
        isSelected 
          ? 'bg-white/40 backdrop-blur-sm shadow-lg' 
          : 'bg-transparent'
      }`}
      layoutId="nav-background"
      transition={{ type: "spring", stiffness: 300, damping: 30 }}
    />
    
    <motion.div
      className="relative z-10 flex flex-col items-center space-y-1"
      animate={{
        scale: isSelected ? 1.1 : 1,
      }}
      transition={{ duration: 0.2 }}
    >
      <motion.div
        animate={{
          rotate: isSelected ? [0, -10, 10, 0] : 0,
        }}
        transition={{ duration: 0.5 }}
        className="text-2xl"
      >
        {isSelected ? selectedIcon : icon}
      </motion.div>
      
      <motion.span
        className={`text-xs font-medium transition-colors duration-300 ${
          isSelected 
            ? 'text-purple-700' 
            : 'text-gray-500'
        }`}
        animate={{
          fontSize: isSelected ? '13px' : '12px',
          fontWeight: isSelected ? '600' : '500',
        }}
      >
        {label}
      </motion.span>
    </motion.div>
  </motion.button>
);

export default function LiquidGlassNavBar({ activeTab, onTabChange }) {
  const navItems = [
    {
      id: 'dashboard',
      icon: '📊',
      selectedIcon: '📈',
      label: 'Dashboard'
    },
    {
      id: 'history',
      icon: '📋',
      selectedIcon: '📚',
      label: 'History'
    }
  ];

  return (
    <motion.div
      initial={{ y: 100, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ duration: 0.8, ease: "easeOut" }}
      className="fixed bottom-4 left-4 right-4 z-50"
    >
      <div className="relative">
        {/* Glassmorphism Container */}
        <div className="backdrop-blur-xl bg-white/20 border border-white/30 rounded-3xl shadow-2xl overflow-hidden">
          {/* Gradient Overlay */}
          <div className="absolute inset-0 bg-gradient-to-r from-white/10 via-white/5 to-white/10" />
          
          {/* Navigation Items */}
          <div className="relative flex items-center justify-around py-2 px-4">
            {navItems.map((item) => (
              <NavItem
                key={item.id}
                icon={item.icon}
                selectedIcon={item.selectedIcon}
                label={item.label}
                isSelected={activeTab === item.id}
                onClick={() => onTabChange(item.id)}
              />
            ))}
          </div>
        </div>

        {/* Floating Particles Effect */}
        <div className="absolute inset-0 pointer-events-none">
          {[...Array(6)].map((_, i) => (
            <motion.div
              key={i}
              className="absolute w-1 h-1 bg-white/30 rounded-full"
              style={{
                left: `${20 + i * 15}%`,
                top: '50%',
              }}
              animate={{
                y: [0, -20, 0],
                opacity: [0.3, 0.8, 0.3],
              }}
              transition={{
                duration: 3,
                repeat: Infinity,
                delay: i * 0.5,
                ease: "easeInOut",
              }}
            />
          ))}
        </div>
      </div>
    </motion.div>
  );
}


