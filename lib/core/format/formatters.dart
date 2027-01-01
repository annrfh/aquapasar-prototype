String formatMoney(double amount) {
  return 'RM ${amount.toStringAsFixed(2)}';
}

String formatUnitQuantity(int quantity, String unit) {
  if (quantity == 1) {
    return '$quantity $unit';
  }
  if (unit == 'bunch') {
    return '$quantity bunches';
  }
  return '$quantity $unit';
}

String formatHarvestedDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final value = DateTime(date.year, date.month, date.day);
  if (value == today) return 'Today';
  if (value == today.subtract(const Duration(days: 1))) {
    return 'Yesterday';
  }
  return '${value.day} ${_monthNames[value.month - 1]} ${value.year}';
}

String formatScheduledDate(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final hour = date.hour == 0
      ? 12
      : (date.hour > 12 ? date.hour - 12 : date.hour);
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${weekdays[date.weekday - 1]} ${date.day} ${_monthNames[date.month - 1]}, $hour:$minute $period';
}

const _monthNames = [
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
  'Dec',
];
