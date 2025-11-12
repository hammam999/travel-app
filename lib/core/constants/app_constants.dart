class AppConstants {
  static const String appName = 'تطبيق تأشيرات العمرة والزيارة';
  static const String currency = 'SDG';
  static const String currencySymbol = 'ج.س';
  
  static const String adminRole = 'admin';
  static const String userRole = 'user';
}

class FirebaseCollections {
  static const String users = 'users';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String banners = 'banners';
  static const String orders = 'orders';
  static const String settings = 'settings';
}

class OrderStatus {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String rejected = 'rejected';
  static const String completed = 'completed';
  
  static String getStatusText(String status) {
    switch (status) {
      case pending:
        return 'قيد المراجعة';
      case accepted:
        return 'تم القبول';
      case rejected:
        return 'تم الرفض';
      case completed:
        return 'مكتمل';
      default:
        return status;
    }
  }
}
