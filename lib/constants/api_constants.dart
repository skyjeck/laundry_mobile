class ApiConstants {
  static const String baseUrl =
      'https://reuben-uranic-subaggregately.ngrok-free.dev/freshclean/api';
  // static const String baseUrl = 'http://192.168.1.54/freshclean/api';
  static const String loginEndpoint = '$baseUrl/login-data.php';
  static const String signupEndpoint = '$baseUrl/signup-data.php';
  static const String dashboardEndpoint = '$baseUrl/get_user_dashboard.php';
  static const String servicesEndpoint = '$baseUrl/get-services.php';
  static const String ordersEndpoint = '$baseUrl/get_customer_orders.php';
  static const String profileEndpoint = '$baseUrl/get_user_profile.php';
  static const String changePasswordEndpoint = '$baseUrl/change_password.php';
  static const String trackOrderEndpoint = '$baseUrl/get_tracking_details.php';
  static const String forgotPasswordEndpoint = '$baseUrl/forgot_password.php';
  static const String pickupEndpoint = '$baseUrl/pickup.php';
  static const String verifyPaymentEndpoint = '$baseUrl/verify-payment.php';
  static const String initializePaymentEndpoint = '$baseUrl/init-payment.php';
}
