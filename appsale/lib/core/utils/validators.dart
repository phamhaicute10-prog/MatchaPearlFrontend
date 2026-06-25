class AppValidators {
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Vui lòng nhập mật khẩu';
    }

    if (value.length < 6) {
      return 'Mật khẩu phải dài ít nhất 6 kí tự';
    }

    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ IN HOA';
    }

    if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ in thường';
    }

    if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
      return 'Mật khẩu phải chứa ít nhất 1 chữ số';
    }

    if (!RegExp(r'(?=.*[\W_])').hasMatch(value)) {
      return 'Mật khẩu phải chứa ít nhất 1 kí tự đặc biệt';
    }

    return null;
  }
}
