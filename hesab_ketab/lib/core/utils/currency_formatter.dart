import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static const Map<String, String> persianDigits = {
    '0': '۰',
    '1': '۱',
    '2': '۲',
    '3': '۳',
    '4': '۴',
    '5': '۵',
    '6': '۶',
    '7': '۷',
    '8': '۸',
    '9': '۹',
  };

  static const Map<String, String> englishDigits = {
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  /// Convert English digits to Persian digits
  static String toPersianDigits(dynamic input) {
    String res = input.toString();
    persianDigits.forEach((en, fa) {
      res = res.replaceAll(en, fa);
    });
    return res;
  }

  /// Format an amount directly in Toman
  static String formatToman(num amount) => formatAmount(amount, currency: 'تومان');

  /// Convert Persian / Arabic digits to English digits
  static String toEnglishDigits(String input) {
    String res = input;
    englishDigits.forEach((fa, en) {
      res = res.replaceAll(fa, en);
    });
    return res;
  }

  /// Format a non-monetary integer/identifier (e.g. calendar year, day, count, index)
  /// with optional Persian digits and NO thousands comma separator.
  static String formatDigits(dynamic value, {bool usePersianDigits = true}) {
    final raw = value.toString();
    return usePersianDigits ? toPersianDigits(raw) : raw;
  }

  /// Format a numeric amount with thousands comma separators and optional Persian digits
  static String formatNumber(num amount, {bool usePersianDigits = true, int decimalDigits = 0}) {
    final formatter = NumberFormat.decimalPattern();
    if (decimalDigits > 0) {
      formatter.minimumFractionDigits = 0;
      formatter.maximumFractionDigits = decimalDigits;
    }
    String formatted = formatter.format(amount);
    return usePersianDigits ? toPersianDigits(formatted) : formatted;
  }

  /// Format an amount with currency symbol
  /// e.g. "۱۲,۴۵۰,۰۰۰ تومان"
  static String formatAmount(
    num amount, {
    String currency = 'تومان',
    bool showSign = false,
    bool isExpense = false,
    bool usePersianDigits = true,
  }) {
    num absVal = amount.abs();
    String formatted = formatNumber(absVal, usePersianDigits: usePersianDigits);
    String sign = '';
    if (showSign) {
      if (amount < 0 || isExpense) {
        sign = '- ';
      } else if (amount > 0) {
        sign = '+ ';
      }
    }
    return '$sign$formatted $currency';
  }

  /// Clean input string (remove English/Persian commas, spaces, text currency suffix, convert Persian digits) and parse to double
  static double parseAmount(String input) {
    String english = toEnglishDigits(input)
        .replaceAll(',', '')
        .replaceAll('،', '')
        .replaceAll('٬', '')
        .replaceAll('٫', '.')
        .trim();
    if (english.isEmpty) return 0.0;
    final isNegative = english.contains('-');
    final digitsAndDot = english.replaceAll(RegExp(r'[^\d.]'), '');
    if (digitsAndDot.isEmpty) return 0.0;
    final val = double.tryParse(digitsAndDot) ?? 0.0;
    return isNegative ? -val : val;
  }

  /// 1 Toman = 10 Rials hardware peg
  static double convertTomanToRial(double toman) => toman * 10;
  static double convertRialToToman(double rial) => rial / 10;

  /// Converts an integer amount into Persian words (e.g. 250000 -> "دویست و پنجاه هزار تومان").
  static String numberToPersianWords(num amount, {String currencyLabel = 'تومان'}) {
    final n = amount.abs().round();
    if (n == 0) return 'صفر $currencyLabel';

    const ones = ['', 'یک', 'دو', 'سه', 'چهار', 'پنج', 'شش', 'هفت', 'هشت', 'نه'];
    const teens = [
      'ده', 'یازده', 'دوازده', 'سیزده', 'چهارده', 'پانزده', 'شانزده', 'هفده', 'هجده', 'نوزده'
    ];
    const tens = ['', '', 'بیست', 'سی', 'چهل', 'پنجاه', 'شصت', 'هفتاد', 'هشتاد', 'نود'];
    const hundreds = ['', 'صد', 'دویست', 'سیصد', 'چهارصد', 'پانصد', 'ششصد', 'هفتصد', 'هشتصد', 'نهصد'];
    const scales = ['', 'هزار', 'میلیون', 'میلیارد', 'هزار میلیارد'];

    String threeDigitsToWords(int val) {
      final parts = <String>[];
      final h = val ~/ 100;
      final rem = val % 100;
      if (h > 0) parts.add(hundreds[h]);
      if (rem >= 10 && rem < 20) {
        parts.add(teens[rem - 10]);
      } else {
        final t = rem ~/ 10;
        final o = rem % 10;
        if (t > 0) parts.add(tens[t]);
        if (o > 0) parts.add(ones[o]);
      }
      return parts.join(' و ');
    }

    final chunks = <String>[];
    var temp = n;
    var scaleIdx = 0;
    while (temp > 0 && scaleIdx < scales.length) {
      final chunk = temp % 1000;
      if (chunk > 0) {
        final words = threeDigitsToWords(chunk);
        final scale = scales[scaleIdx];
        chunks.insert(0, scale.isEmpty ? words : '$words $scale');
      }
      temp ~/= 1000;
      scaleIdx++;
    }

    final signPrefix = amount < 0 ? 'منفی ' : '';
    final joined = chunks.join(' و ');
    return currencyLabel.isEmpty ? '$signPrefix$joined' : '$signPrefix$joined $currencyLabel';
  }
}

/// Real-time input formatter that adds thousands separators (commas) as the user types,
/// supporting both English and Persian/Arabic digits, and preserving cursor position smoothly.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final bool allowDecimal;
  final int maxDecimalDigits;

  const ThousandsSeparatorInputFormatter({
    this.allowDecimal = false,
    this.maxDecimalDigits = 2,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Handle backspace when the deleted character was a comma
    if (oldValue.text.length == newValue.text.length + 1 &&
        oldValue.selection.isCollapsed &&
        oldValue.selection.end > 0) {
      final deletedChar = oldValue.text[oldValue.selection.end - 1];
      if (deletedChar == ',' || deletedChar == '،' || deletedChar == '٬') {
        final deletePos = oldValue.selection.end - 2;
        if (deletePos >= 0) {
          final adjusted = oldValue.text.substring(0, deletePos) +
              oldValue.text.substring(oldValue.selection.end);
          return _formatString(adjusted, oldValue, deletePos);
        }
      }
    }

    return _formatString(newValue.text, newValue, newValue.selection.end);
  }

  TextEditingValue _formatString(String rawInput, TextEditingValue originalValue, int rawCursorOffset) {
    final englishText = CurrencyFormatter.toEnglishDigits(rawInput);

    if (!allowDecimal) {
      final digitsOnly = englishText.replaceAll(RegExp(r'[^\d]'), '');
      if (digitsOnly.isEmpty) {
        return const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0));
      }

      final formatted = _formatDigitsWithCommas(digitsOnly);

      // Count digits before cursor in raw input
      int digitsBeforeCursor = 0;
      final safeOffset = rawCursorOffset.clamp(0, rawInput.length);
      for (int i = 0; i < safeOffset; i++) {
        if (RegExp(r'[\d۰-۹٠-٩]').hasMatch(rawInput[i])) {
          digitsBeforeCursor++;
        }
      }

      // Calculate matching offset in formatted string
      int newOffset = 0;
      int digitsSeen = 0;
      while (newOffset < formatted.length && digitsSeen < digitsBeforeCursor) {
        if (RegExp(r'\d').hasMatch(formatted[newOffset])) {
          digitsSeen++;
        }
        newOffset++;
      }

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: newOffset.clamp(0, formatted.length)),
      );
    } else {
      // Allow decimal point
      final clean = englishText.replaceAll(RegExp(r'[^\d.]'), '');
      final parts = clean.split('.');
      final integerDigits = parts[0];
      final formattedInteger = integerDigits.isEmpty ? '' : _formatDigitsWithCommas(integerDigits);

      String formatted = formattedInteger;
      if (parts.length > 1) {
        String decimalPart = parts.sublist(1).join('');
        if (decimalPart.length > maxDecimalDigits) {
          decimalPart = decimalPart.substring(0, maxDecimalDigits);
        }
        formatted = '$formattedInteger.$decimalPart';
      } else if (clean.endsWith('.')) {
        formatted = '$formattedInteger.';
      }

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  static String _formatDigitsWithCommas(String digits) {
    // Strip leading zeros unless string is '0'
    String trimmed = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (trimmed.isEmpty) trimmed = '0';

    final buffer = StringBuffer();
    final len = trimmed.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(trimmed[i]);
    }
    return buffer.toString();
  }
}
