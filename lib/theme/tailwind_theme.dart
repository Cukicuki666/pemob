import 'package:flutter/material.dart';

class TailwindTheme {
  // Tailwind Color Palette
  static const Map<String, Color> colors = {
    // Grays
    'gray-50': Color(0xFFF9FAFB),
    'gray-100': Color(0xFFF3F4F6),
    'gray-200': Color(0xFFE5E7EB),
    'gray-300': Color(0xFFD1D5DB),
    'gray-400': Color(0xFF9CA3AF),
    'gray-500': Color(0xFF6B7280),
    'gray-600': Color(0xFF4B5563),
    'gray-700': Color(0xFF374151),
    'gray-800': Color(0xFF1F2937),
    'gray-900': Color(0xFF111827),
    
    // Blues
    'blue-50': Color(0xFFEFF6FF),
    'blue-100': Color(0xFFDBEAFE),
    'blue-200': Color(0xFFBFDBFE),
    'blue-300': Color(0xFF93C5FD),
    'blue-400': Color(0xFF60A5FA),
    'blue-500': Color(0xFF3B82F6),
    'blue-600': Color(0xFF2563EB),
    'blue-700': Color(0xFF1D4ED8),
    'blue-800': Color(0xFF1E40AF),
    'blue-900': Color(0xFF1E3A8A),
    
    // Greens
    'green-50': Color(0xFFF0FDF4),
    'green-100': Color(0xFFDCFCE7),
    'green-200': Color(0xFFBBF7D0),
    'green-300': Color(0xFF86EFAC),
    'green-400': Color(0xFF4ADE80),
    'green-500': Color(0xFF22C55E),
    'green-600': Color(0xFF16A34A),
    'green-700': Color(0xFF15803D),
    'green-800': Color(0xFF166534),
    'green-900': Color(0xFF14532D),
    
    // Reds
    'red-50': Color(0xFFFEF2F2),
    'red-100': Color(0xFFFEE2E2),
    'red-200': Color(0xFFFECACA),
    'red-300': Color(0xFFFCA5A5),
    'red-400': Color(0xFFF87171),
    'red-500': Color(0xFFEF4444),
    'red-600': Color(0xFFDC2626),
    'red-700': Color(0xFFB91C1C),
    'red-800': Color(0xFF991B1B),
    'red-900': Color(0xFF7F1D1D),
    
    // Purples
    'purple-50': Color(0xFFFAF5FF),
    'purple-100': Color(0xFFF3E8FF),
    'purple-200': Color(0xFFE9D5FF),
    'purple-300': Color(0xFFD8B4FE),
    'purple-400': Color(0xFFC084FC),
    'purple-500': Color(0xFFA855F7),
    'purple-600': Color(0xFF9333EA),
    'purple-700': Color(0xFF7C3AED),
    'purple-800': Color(0xFF6B21A8),
    'purple-900': Color(0xFF581C87),
    
    // Oranges
    'orange-50': Color(0xFFFFF7ED),
    'orange-100': Color(0xFFFFEDD5),
    'orange-200': Color(0xFFFED7AA),
    'orange-300': Color(0xFFFDBA74),
    'orange-400': Color(0xFFFB923C),
    'orange-500': Color(0xFFF97316),
    'orange-600': Color(0xFFEA580C),
    'orange-700': Color(0xFFC2410C),
    'orange-800': Color(0xFF9A3412),
    'orange-900': Color(0xFF7C2D12),
    
    // Yellows
    'yellow-50': Color(0xFFFEFCE8),
    'yellow-100': Color(0xFFFEF3C7),
    'yellow-200': Color(0xFFFDE68A),
    'yellow-300': Color(0xFFFCD34D),
    'yellow-400': Color(0xFFFBBF24),
    'yellow-500': Color(0xFFF59E0B),
    'yellow-600': Color(0xFFD97706),
    'yellow-700': Color(0xFFB45309),
    'yellow-800': Color(0xFF92400E),
    'yellow-900': Color(0xFF78350F),
  };

  // Tailwind Spacing System
  static const Map<String, double> spacing = {
    '0': 0,
    '0.5': 2,
    '1': 4,
    '1.5': 6,
    '2': 8,
    '2.5': 10,
    '3': 12,
    '3.5': 14,
    '4': 16,
    '5': 20,
    '6': 24,
    '7': 28,
    '8': 32,
    '9': 36,
    '10': 40,
    '11': 44,
    '12': 48,
    '14': 56,
    '16': 64,
    '20': 80,
    '24': 96,
    '28': 112,
    '32': 128,
    '36': 144,
    '40': 160,
    '44': 176,
    '48': 192,
    '52': 208,
    '56': 224,
    '60': 240,
    '64': 256,
    '72': 288,
    '80': 320,
    '96': 384,
  };

  // Tailwind Border Radius
  static const Map<String, BorderRadius> borderRadius = {
    'none': BorderRadius.zero,
    'sm': BorderRadius.all(Radius.circular(2)),
    'default': BorderRadius.all(Radius.circular(4)),
    'md': BorderRadius.all(Radius.circular(6)),
    'lg': BorderRadius.all(Radius.circular(8)),
    'xl': BorderRadius.all(Radius.circular(12)),
    '2xl': BorderRadius.all(Radius.circular(16)),
    '3xl': BorderRadius.all(Radius.circular(24)),
    'full': BorderRadius.all(Radius.circular(9999)),
  };

  // Tailwind Shadow System
  static const Map<String, List<BoxShadow>> shadows = {
    'sm': [
      BoxShadow(
        color: Color(0x00000000),
        blurRadius: 1,
        offset: Offset(0, 1),
      ),
    ],
    'default': [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 1,
        offset: Offset(0, 1),
      ),
    ],
    'md': [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 6,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 1,
        offset: Offset(0, 2),
      ),
    ],
    'lg': [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 15,
        offset: Offset(0, 10),
      ),
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 3,
        offset: Offset(0, 4),
      ),
    ],
    'xl': [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 25,
        offset: Offset(0, 20),
      ),
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 10,
        offset: Offset(0, 10),
      ),
    ],
    '2xl': [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 50,
        offset: Offset(0, 25),
      ),
    ],
  };

  // Tailwind Typography
  static const Map<String, TextStyle> textStyles = {
    'xs': TextStyle(fontSize: 12, height: 1.5),
    'sm': TextStyle(fontSize: 14, height: 1.5),
    'base': TextStyle(fontSize: 16, height: 1.5),
    'lg': TextStyle(fontSize: 18, height: 1.5),
    'xl': TextStyle(fontSize: 20, height: 1.5),
    '2xl': TextStyle(fontSize: 24, height: 1.25),
    '3xl': TextStyle(fontSize: 30, height: 1.25),
    '4xl': TextStyle(fontSize: 36, height: 1.25),
    '5xl': TextStyle(fontSize: 48, height: 1),
    '6xl': TextStyle(fontSize: 60, height: 1),
    '7xl': TextStyle(fontSize: 72, height: 1),
    '8xl': TextStyle(fontSize: 96, height: 1),
    '9xl': TextStyle(fontSize: 128, height: 1),
  };

  // Helper methods
  static Color getColor(String colorName) {
    return colors[colorName] ?? Colors.black;
  }

  static double getSpacing(String spacingName) {
    return spacing[spacingName] ?? 0;
  }

  static BorderRadius getBorderRadius(String radiusName) {
    return borderRadius[radiusName] ?? BorderRadius.zero;
  }

  static List<BoxShadow> getShadow(String shadowName) {
    return shadows[shadowName] ?? [];
  }

  static TextStyle getTextStyle(String textSize) {
    return textStyles[textSize] ?? textStyles['base']!;
  }
}
