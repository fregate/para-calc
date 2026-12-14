// All inputs use hundredths. Keep ratios exact until the result is displayed.
int? parseHundredths(String text) {
  final match = RegExp(r'^([0-9]{1,6})(?:[,.]([0-9]{1,2}))?$')
      .firstMatch(text.trim());
  if (match == null) return null;
  final value =
      int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return value == 0 ? null : value;
}

String decimal(int hundredths) {
  final whole = hundredths ~/ 100;
  final fraction = hundredths % 100;
  if (fraction == 0) return '$whole';
  final tail = fraction
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
  return '$whole,$tail';
}
