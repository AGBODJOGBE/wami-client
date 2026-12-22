/// Formats d'affichage en français (Bénin).
abstract final class Fmt {
  /// 12500 → « 12 500 F »
  static String fcfa(int amount) => '${thousands(amount)} F';

  static String thousands(int n) {
    final s = n.abs().toString();
    final b = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('\u202F');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// 8 → « 8 min », 75 → « 1 h 15 »
  static String minutes(int m) => m < 60 ? '$m min' : '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')}';

  static const _days = ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'];
  static const _months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];

  /// « sam. 27 déc. »
  static String day(DateTime d) => '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  /// « 21 h 30 »
  static String hour(DateTime d) => '${d.hour} h ${d.minute.toString().padLeft(2, '0')}';

  /// « 26-27 déc. »
  static String range(DateTime a, DateTime b) =>
      a.month == b.month ? '${a.day}-${b.day} ${_months[a.month - 1]}' : '${a.day} ${_months[a.month - 1]} - ${b.day} ${_months[b.month - 1]}';
}
