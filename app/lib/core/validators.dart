// Form validators. They mirror AuthService on the server so users get
// instant feedback; the server still validates everything again.

final _mobile = RegExp(r'^01[3-9]\d{8}$');

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Phone number is required.';
  if (!_mobile.hasMatch(phone)) {
    return 'Enter an 11-digit mobile number like 01712345678.';
  }
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.length < 8 ||
      !password.contains(RegExp(r'[A-Za-z]')) ||
      !password.contains(RegExp(r'\d'))) {
    return 'Use at least 8 characters with letters and digits.';
  }
  return null;
}

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.length < 2 || name.length > 80) return 'Name must be 2 to 80 characters.';
  return null;
}
