import 'package:intl/intl.dart';

class DateFormatter {
  static String time(DateTime d) => DateFormat('hh:mm a').format(d);
  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);

  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date(d);
  }
}