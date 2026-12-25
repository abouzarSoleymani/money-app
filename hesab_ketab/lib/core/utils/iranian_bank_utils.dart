import 'package:flutter/services.dart';
import 'currency_formatter.dart';

/// Utilities, formatters, and validators for Iranian bank card numbers (16 digits)
/// and Iranian IBAN / Sheba numbers (`IR` + 24 digits).
class IranianBankUtils {
  /// Extracts English digits only from [input].
  static String digitsOnly(String input) {
    return CurrencyFormatter.toEnglishDigits(input).replaceAll(RegExp(r'\D'), '');
  }

  /// Normalizes a card number to up to 16 English digits (no spaces/dashes).
  static String normalizeCardNumber(String? input) {
    if (input == null) return '';
    final digits = digitsOnly(input);
    return digits.length > 16 ? digits.substring(0, 16) : digits;
  }

  /// Formats a card number into 4-digit groups: `6037 9974 1234 5678`.
  static String formatCardNumber(String? input) {
    final digits = normalizeCardNumber(input);
    if (digits.isEmpty) return '';
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  /// Returns true if empty (optional) or a valid 16-digit Iranian card number.
  static bool isValidCardNumber(String? input) {
    final normalized = normalizeCardNumber(input);
    return normalized.isEmpty || normalized.length == 16;
  }

  /// Normalizes an Iranian IBAN / Sheba to `IR` + up to 24 English digits (no spaces).
  static String normalizeIban(String? input) {
    if (input == null) return '';
    final trimmed = CurrencyFormatter.toEnglishDigits(input).trim().toUpperCase();
    if (trimmed.isEmpty) return '';
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty && (trimmed == 'I' || trimmed == 'IR')) {
      return 'IR';
    }
    if (digits.isEmpty) return '';
    final limited = digits.length > 24 ? digits.substring(0, 24) : digits;
    return 'IR$limited';
  }

  /// Formats an Iranian IBAN / Sheba in readable 4-char groups starting with `IR`:
  /// `IR12 0120 0000 0012 3456 7890 12`.
  static String formatIban(String? input) {
    final normalized = normalizeIban(input);
    if (normalized.isEmpty) return '';
    final buf = StringBuffer();
    for (int i = 0; i < normalized.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(normalized[i]);
    }
    return buf.toString();
  }

  /// Returns true if empty (optional) or a valid 26-char Iranian IBAN (`IR` + 24 digits).
  static bool isValidIban(String? input) {
    final normalized = normalizeIban(input);
    if (normalized.isEmpty) return true;
    return RegExp(r'^IR\d{24}$').hasMatch(normalized);
  }
}

/// Formats Iranian 16-digit bank card numbers in 4-digit groups (`XXXX XXXX XXXX XXXX`).
class IranianCardNumberFormatter extends TextInputFormatter {
  const IranianCardNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final rawDigits = IranianBankUtils.digitsOnly(newValue.text);
    final limited = rawDigits.length > 16 ? rawDigits.substring(0, 16) : rawDigits;
    final formatted = IranianBankUtils.formatCardNumber(limited);

    final selectionIndex = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final digitsBeforeCursor =
        IranianBankUtils.digitsOnly(newValue.text.substring(0, selectionIndex)).length.clamp(0, limited.length);

    int cursorPos = 0;
    int seenDigits = 0;
    while (cursorPos < formatted.length && seenDigits < digitsBeforeCursor) {
      if (formatted[cursorPos] != ' ') seenDigits++;
      cursorPos++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPos),
    );
  }
}

/// Formats Iranian Sheba / IBAN with automatic `IR` prefix and 24 digits (`IRXX XXXX ...`).
class IranianIbanFormatter extends TextInputFormatter {
  const IranianIbanFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final normalized = IranianBankUtils.normalizeIban(newValue.text);
    if (normalized.isEmpty) {
      return const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
    }

    final formatted = IranianBankUtils.formatIban(normalized);
    final selectionIndex = newValue.selection.baseOffset.clamp(0, newValue.text.length);
    final digitsBeforeCursor = IranianBankUtils.digitsOnly(newValue.text.substring(0, selectionIndex)).length;
    final totalDigits = normalized.length > 2 ? normalized.length - 2 : 0;
    final targetDigits = digitsBeforeCursor.clamp(0, totalDigits);

    int cursorPos = formatted.length >= 2 ? 2 : formatted.length;
    int seenDigits = 0;
    while (cursorPos < formatted.length && seenDigits < targetDigits) {
      if (formatted[cursorPos] != ' ') seenDigits++;
      cursorPos++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPos),
    );
  }
}

