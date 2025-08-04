class AdminConstants {
  // Admin credentials - for development/demo purposes
  static const String adminEmail = 'admin@wacci.com';
  static const String adminPassword = 'wacci123456';
  
  // Admin user details
  static const String adminFirstName = 'WACCI';
  static const String adminLastName = 'Admin';
  static const String adminFullName = 'WACCI Admin';
  
  // Admin permissions
  static const List<String> adminPermissions = [
    'manage_products',
    'manage_users',
    'manage_orders',
    'view_analytics',
    'manage_categories',
    'manage_settings',
  ];
  
  // Check if email is admin email
  static bool isAdminEmail(String email) {
    return email.toLowerCase() == adminEmail.toLowerCase();
  }
  
  // Validate admin credentials
  static bool validateAdminCredentials(String email, String password) {
    return email.toLowerCase() == adminEmail.toLowerCase() && 
           password == adminPassword;
  }
}
