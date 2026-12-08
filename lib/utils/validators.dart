import 'package:flutter/services.dart';

/// Kumpulan validator `TextFormField` yang dipakai bersama di seluruh aplikasi.
/// Setiap fungsi mengembalikan pesan error (String) atau null bila input valid.
class Validators {
  Validators._();

  /// Formatter: hanya izinkan angka 0-9.
  static final List<TextInputFormatter> digitsOnly = [
    FilteringTextInputFormatter.digitsOnly,
  ];

  /// Formatter nomor WhatsApp Indonesia (mengelompokkan digit `0812-3456-7890`,
  /// membatasi maksimal 15 digit, dan menormalkan awalan `628` menjadi `08`).
  static final List<TextInputFormatter> whatsappPhone = [
    const IndonesianPhoneFormatter(),
  ];

  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  static String? name(String? value, {String fieldName = 'Nama'}) {
    final error = required(value, fieldName);
    if (error != null) return error;

    final v = value!.trim();
    if (v.length < 3) return '$fieldName minimal 3 karakter';
    if (v.length > 50) return '$fieldName maksimal 50 karakter';
    if (!RegExp(r"^[A-Za-z\s.'\-]+$").hasMatch(v)) {
      return '$fieldName hanya boleh berisi huruf';
    }
    return null;
  }

  /// Menormalkan nomor telepon/WhatsApp: menghapus spasi/tanda baca non-digit
  /// dan mengubah awalan `62` menjadi `0` agar format konsisten di database.
  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '').trim();
    if (digits.startsWith('62') && digits.length >= 11) {
      return '0${digits.substring(2)}';
    }
    return digits;
  }

  /// Nomor telepon/WhatsApp: wajib, hanya angka, 9-15 digit.
  static String? phone(String? value, {String fieldName = 'Nomor WhatsApp'}) {
    final error = required(value, fieldName);
    if (error != null) return error;

    final v = normalizePhone(value!);
    if (!RegExp(r'^\d+$').hasMatch(v)) {
      return '$fieldName hanya boleh berisi angka';
    }
    if (v.length < 9) return '$fieldName minimal 9 digit';
    if (v.length > 15) return '$fieldName maksimal 15 digit';
    return null;
  }

  /// Password: wajib; [minLength] > 0 untuk memberlakukan panjang minimum.
  static String? password(String? value,
      {String fieldName = 'Password', int minLength = 0}) {
    final error = required(value, fieldName);
    if (error != null) return error;

    if (minLength > 0 && value!.trim().length < minLength) {
      return '$fieldName minimal $minLength karakter';
    }
    return null;
  }

  /// Validasi konfirmasi kata sandi agar cocok dengan kata sandi utama.
  static String? confirmPassword(
    String? value,
    String originalPassword, {
    String fieldName = 'Konfirmasi Password',
  }) {
    final error = required(value, fieldName);
    if (error != null) return error;
    if (value!.trim() != originalPassword.trim()) {
      return '$fieldName tidak cocok dengan password';
    }
    return null;
  }

  /// OTP: wajib, tepat [length] digit angka.
  static String? otp(String? value, {int length = 4}) {
    final error = required(value, 'Kode OTP');
    if (error != null) return error;

    final v = value!.trim();
    if (!RegExp(r'^\d+$').hasMatch(v) || v.length != length) {
      return 'Kode OTP harus $length digit angka';
    }
    return null;
  }

  /// Teks opsional dengan batas panjang maksimum.
  static String? optionalText(String? value,
      {required int maxLength, String fieldName = 'Catatan'}) {
    if (value != null && value.trim().length > maxLength) {
      return '$fieldName maksimal $maxLength karakter';
    }
    return null;
  }
}

/// Formatter input nomor WhatsApp Indonesia agar mudah dibaca (`0812-3456-7890`).
class IndonesianPhoneFormatter extends TextInputFormatter {
  final int maxDigits;

  const IndonesianPhoneFormatter({this.maxDigits = 15});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final selectionEnd = newValue.selection.end.clamp(0, raw.length);

    int digitsBeforeCursor = 0;
    for (var i = 0; i < selectionEnd; i++) {
      final code = raw.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        digitsBeforeCursor++;
      }
    }

    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('628')) {
      digits = '0${digits.substring(2)}';
      if (digitsBeforeCursor >= 2) {
        digitsBeforeCursor = (digitsBeforeCursor - 1).clamp(0, digits.length);
      }
    }

    if (digits.length > maxDigits) {
      digits = digits.substring(0, maxDigits);
    }
    digitsBeforeCursor = digitsBeforeCursor.clamp(0, digits.length);

    final buffer = StringBuffer();
    int targetCursorOffset = 0;
    int digitCount = 0;

    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0 && i <= 8) {
        buffer.write('-');
      }
      if (digitCount == digitsBeforeCursor) {
        targetCursorOffset = buffer.length;
      }
      buffer.write(digits[i]);
      digitCount++;
    }
    if (digitCount == digitsBeforeCursor) {
      targetCursorOffset = buffer.length;
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: targetCursorOffset.clamp(0, formatted.length),
      ),
    );
  }
}
