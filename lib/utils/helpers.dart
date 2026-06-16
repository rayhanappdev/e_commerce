import 'package:intl/intl.dart';

class Helpers {
  static String formatPrice(double price) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return '৳${formatter.format(price)}';
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static int discountPercent(double originalPrice, double discountedPrice) {
    if (originalPrice <= 0) return 0;
    return (((originalPrice - discountedPrice) / originalPrice) * 100).round();
  }

  static String getOrderStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return '#FFA726';
      case 'processing':
        return '#42A5F5';
      case 'shipped':
        return '#7E57C2';
      case 'delivered':
        return '#66BB6A';
      case 'cancelled':
        return '#EF5350';
      default:
        return '#9E9E9E';
    }
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
}