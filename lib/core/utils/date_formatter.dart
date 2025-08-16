import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('MMM dd, yyyy • hh:mm:ss a');
    return formatter.format(dateTime);
  }
}