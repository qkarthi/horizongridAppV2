bool isValidSchedule(String raw) {
  if (!raw.startsWith("z") || raw.length < 18) return false;

  final onHour = int.tryParse(raw.substring(3, 5)) ?? 0;
  final onMin = int.tryParse(raw.substring(5, 7)) ?? 0;
  final offHour = int.tryParse(raw.substring(7, 9)) ?? 0;
  final offMin = int.tryParse(raw.substring(9, 11)) ?? 0;

  final dayBits = raw.substring(11, 18); // SMTWTFS

  final isTimeValid =
  !(onHour == 0 && onMin == 0 && offHour == 0 && offMin == 0);
  final isDayValid = dayBits.contains('1'); // at least one day selected

  return isTimeValid && isDayValid;
}