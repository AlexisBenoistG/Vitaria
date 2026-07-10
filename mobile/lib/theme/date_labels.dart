const List<String> kDayAbbr = ['Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam'];
const List<String> kDayFull = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi'];
const List<String> kMonths = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
  'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
];

/// Sunday=0 .. Saturday=6, matching the backend's `days` weekday encoding.
int weekdayIndexForOffset(int offsetDays) {
  final date = DateTime.now().add(Duration(days: offsetDays));
  return date.weekday % 7; // Dart: Mon=1..Sun=7 -> Sun=0..Sat=6
}

String dateFilterLabel(int offsetDays) {
  final date = DateTime.now().add(Duration(days: offsetDays));
  final weekday = weekdayIndexForOffset(offsetDays);
  if (offsetDays == 0) return "Aujourd'hui";
  if (offsetDays == 1) return 'Demain';
  return '${kDayFull[weekday]} ${date.day} ${kMonths[date.month - 1]}';
}
