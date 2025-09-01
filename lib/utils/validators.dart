
class Validators {
  static String? required(String? v, {String field = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? v) {
    final base = required(v, field: 'Email');
    if (base != null) return base;
    final re = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
    if (!re.hasMatch(v!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? v) {
    final base = required(v, field: 'Password');
    if (base != null) return base;
    final s = v!;
    if (s.length < 8) return 'Min 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(s)) return 'Include at least one uppercase';
    if (!RegExp(r'[a-z]').hasMatch(s)) return 'Include at least one lowercase';
    if (!RegExp(r'[0-9]').hasMatch(s)) return 'Include at least one number';
    return null;
  }
}
