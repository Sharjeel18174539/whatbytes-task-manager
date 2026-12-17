import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// "1 May"
  static String short(DateTime d) => DateFormat('d MMM').format(d);

  /// "Today, 1 May"
  static String headerLabel(DateTime d) =>
      'Today, ${DateFormat('d MMMM').format(d)}';

  /// "Mon, 1 May 2026"
  static String long(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);
}
