import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _monthYearFormat = DateFormat('MMM yyyy');
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  static int calculateMonthsStayed(DateTime startDate, DateTime currentDate) {
    int yearsDiff = currentDate.year - startDate.year;
    int monthsDiff = currentDate.month - startDate.month;
    return (yearsDiff * 12) + monthsDiff;
  }
}
