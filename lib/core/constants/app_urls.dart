class AppUrls {
  // ---------------------------------------------------------------------------
  // BASE URL CONFIGURATION
  // ---------------------------------------------------------------------------
  static const String baseUrl = 'http://192.168.144.71:8000/api';

  static const String storageUrl = 'http://192.168.144.71:8000/storage';

  // ---------------------------------------------------------------------------
  // AUTH ROUTES
  // ---------------------------------------------------------------------------
  static const String login = '$baseUrl/login';
  static const String register = '$baseUrl/register';
  static const String logout = '$baseUrl/logout';
  static const String user = '$baseUrl/user';

  // ---------------------------------------------------------------------------
  // APARTMENT ROUTES
  // ---------------------------------------------------------------------------
  static const String apartments = '$baseUrl/apartments';

  // ---------------------------------------------------------------------------
  // BOOKING ROUTES
  // ---------------------------------------------------------------------------
  static const String bookings = '$baseUrl/bookings';
  static const String myBookings = '$baseUrl/my-bookings';

  // ---------------------------------------------------------------------------
  // FEATURES ROUTES
  // ---------------------------------------------------------------------------
  static const String favorites = '$baseUrl/favorites';
  static const String ratings = '$baseUrl/ratings';
}
