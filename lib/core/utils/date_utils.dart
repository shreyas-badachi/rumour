import 'package:intl/intl.dart';

class DateHelper {
  static String formatDate(DateTime date) {
    final now = DateTime.now();

    final today =
    DateTime(now.year, now.month, now.day);

    final yesterday =
    today.subtract(const Duration(days: 1));

    final messageDate =
    DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return "Today";
    }

    if (messageDate == yesterday) {
      return "Yesterday";
    }

    return DateFormat("dd MMM yyyy")
        .format(date);
  }

  static bool isNewDay(
      DateTime current,
      DateTime? previous,
      ) {
    if (previous == null) return true;

    return current.day != previous.day ||
        current.month != previous.month ||
        current.year != previous.year;
  }
}