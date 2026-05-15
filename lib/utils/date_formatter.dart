import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime dateTime) {
    return DateFormat(
      'd MMMM yyyy',
      'ru_RU',
    ).format(dateTime);
  }

  static String formatTime(DateTime dateTime) {
    return DateFormat(
      'HH:mm',
      'ru_RU',
    ).format(dateTime);
  }

  static String formatDateTime(DateTime dateTime) {
    return "${formatDate(dateTime)} • ${formatTime(dateTime)}";
  }
}