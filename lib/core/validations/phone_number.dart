typedef RequestPhone = Future<PhoneNumber?> Function();

class PhoneNumber {
  final String dial;
  final String national;
  const PhoneNumber._(this.dial, this.national);
  String get key => '$dial$national';
  String get international => '+$key';

  static String digits(String value) => value.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'), (m) => (m[0]!.codeUnitAt(0) % 16).toString());

  static PhoneNumber? parse(String value, String countryCode) {
    final dial = countryCode.trim().replaceFirst(RegExp(r'^\+'), '');
    if (!RegExp(r'^[1-9][0-9]{0,3}$').hasMatch(dial)) return null;
    var number = digits(value).replaceAll(RegExp(r'[\s().-]'), '');
    if (number.startsWith('00')) number = '+${number.substring(2)}';
    if (number.startsWith('+')) {
      if (!number.startsWith('+$dial')) return null;
      number = number.substring(1 + dial.length);
    } else if (dial == '20' && RegExp(r'^200?1[0-9]{9}$').hasMatch(number)) {
      number = number.substring(2);
    }
    // Egypt and most national dial plans use a trunk zero. Italy retains it.
    if (dial != '39' && number.startsWith('0')) number = number.substring(1);
    if (!RegExp(r'^[0-9]{6,14}$').hasMatch(number) ||
        (number.startsWith('0') && dial != '39') ||
        number.length + dial.length > 15 ||
        number.length + dial.length < 8) {
      return null;
    }
    if (dial == '20' && !RegExp(r'^1[0-9]{9}$').hasMatch(number)) return null;
    return PhoneNumber._(dial, number);
  }

  // During rollout, old entries can be indexed under a local or full number.
  Set<String> get legacyKeys => {national, '0$national', key, '00$key'};
}
