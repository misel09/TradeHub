// lib/utils/app_constants.dart
// App-wide constants

class AppConstants {
  // Razorpay test key — replace with your actual key from razorpay.com/dashboard
  static const String razorpayKey = 'rzp_test_XXXXXXXXXXXXXXXX';

  // Currency
  static const String currencySymbol = '₹';
  static const String currency = 'INR';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String reviewsCollection = 'reviews';
  static const String chatRoomsCollection = 'chatRooms';

  // Shared Preferences keys
  static const String themeKey = 'theme_mode';

  // Validation
  static const int minPasswordLength = 6;
  static const double maxImageSizeMB = 5.0;
  static const int maxProductImages = 4;
}
