import 'package:material_ui/material_ui.dart';

class AppConstants {
  static const String appName = 'Duka Letu';
  static const String themeKey = 'isDarkMode';
  static const int lowStockLimit = 5;
  static const String cloudinaryCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );
  static const String cloudinaryUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
  );

  // SharedPreferences key
}

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
}

class AppColors {
  // Brand colours
  static const Color primary = Color(0xFF1F6FEB);
  static const Color secondary = Color(0xFFF5A623);
  static const Color error = Color(0xFFD32F2F);

  // Light theme
  static const Color lightBackground = Color(0xFFF6F9FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F1F3D);

  // Dark theme
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF16213A);
  static const Color darkText = Color(0xFFF1F5FF);

  // Bottom bar highlight (20% blue)
  static const Color navIndicator = Color(0x331F6FEB);
}

class AppImages {
  static const String logo = 'assets/images/logo.png';
  static const String banner = 'assets/images/banner.jpg';
}

class FirestorePaths {
  static const String users = 'users';
  static const String products = 'products';
  static const String orders = 'orders';
}
