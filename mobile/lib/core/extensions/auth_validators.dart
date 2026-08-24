/// Client-side auth field checks aligned with API validate tags:
/// register: email, password min=8, first/last name required
/// login: email, password required
extension AuthStringValidators on String {
  static final _emailRe = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  bool get isValidEmail {
    final v = trim();
    if (v.isEmpty || v.length > 254) return false;
    return _emailRe.hasMatch(v);
  }

  bool get isValidPassword => length >= 8;

  bool get isValidPersonName => trim().isNotEmpty;
}
