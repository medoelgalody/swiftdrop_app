/// Display formatting helpers (kept dependency-free on purpose).
String money(double v) => 'EGP ${v.toStringAsFixed(2)}';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec'
];

String formatClock(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String formatDateTime(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}, ${formatClock(d)}';

String formatSeconds(DateTime d) {
  final s = d.second.toString().padLeft(2, '0');
  final base = formatClock(d); // "h:mm AM"
  final parts = base.split(' ');
  return '${parts[0]}:$s ${parts[1]}';
}
