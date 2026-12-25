import 'package:flutter/services.dart';
import 'currency_formatter.dart';

class IranianBankInfo {
  final String id;
  final String nameFa;
  final String nameEn;
  final List<String> cardPrefixes;
  final List<String> ibanBankCodes;
  final Color primaryColor;
  final Color secondaryColor;

  const IranianBankInfo({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    required this.cardPrefixes,
    required this.ibanBankCodes,
    required this.primaryColor,
    required this.secondaryColor,
  });

  String localizedName(bool isPersian) => isPersian ? nameFa : nameEn;
}

/// Utilities, formatters, validators, and complete Iranian bank BIN/IBAN detector.
class IranianBankUtils {
  /// Comprehensive registry of Iranian banks & credit institutions.
  /// Longer prefixes (e.g. 8-digit Blu Bank) are matched before 6-digit BINs.
  static const List<IranianBankInfo> banks = [
    IranianBankInfo(
      id: 'blu',
      nameFa: 'بلو بانک (سامان)',
      nameEn: 'Blu Bank',
      cardPrefixes: ['62198619', '62198618'],
      ibanBankCodes: [],
      primaryColor: Color(0xFF0284C7),
      secondaryColor: Color(0xFF06B6D4),
    ),
    IranianBankInfo(
      id: 'melli',
      nameFa: 'بانک ملی ایران',
      nameEn: 'Bank Melli Iran',
      cardPrefixes: ['603799', '170019'],
      ibanBankCodes: ['017'],
      primaryColor: Color(0xFF1E3A8A),
      secondaryColor: Color(0xFFB45309),
    ),
    IranianBankInfo(
      id: 'mellat',
      nameFa: 'بانک ملت',
      nameEn: 'Bank Mellat',
      cardPrefixes: ['610433', '991975'],
      ibanBankCodes: ['012'],
      primaryColor: Color(0xFF991B1B),
      secondaryColor: Color(0xFFDC2626),
    ),
    IranianBankInfo(
      id: 'saderat',
      nameFa: 'بانک صادرات ایران',
      nameEn: 'Bank Saderat Iran',
      cardPrefixes: ['603769'],
      ibanBankCodes: ['019'],
      primaryColor: Color(0xFF1E40AF),
      secondaryColor: Color(0xFF2563EB),
    ),
    IranianBankInfo(
      id: 'tejarat',
      nameFa: 'بانک تجارت',
      nameEn: 'Bank Tejarat',
      cardPrefixes: ['627353', '585983'],
      ibanBankCodes: ['018'],
      primaryColor: Color(0xFF0369A1),
      secondaryColor: Color(0xFF0284C7),
    ),
    IranianBankInfo(
      id: 'sepah',
      nameFa: 'بانک سپه',
      nameEn: 'Bank Sepah',
      cardPrefixes: ['589210'],
      ibanBankCodes: ['015'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFD97706),
    ),
    IranianBankInfo(
      id: 'keshavarzi',
      nameFa: 'بانک کشاورزی',
      nameEn: 'Bank Keshavarzi',
      cardPrefixes: ['603770', '639217'],
      ibanBankCodes: ['016'],
      primaryColor: Color(0xFF166534),
      secondaryColor: Color(0xFF16A34A),
    ),
    IranianBankInfo(
      id: 'maskan',
      nameFa: 'بانک مسکن',
      nameEn: 'Bank Maskan',
      cardPrefixes: ['628023'],
      ibanBankCodes: ['014'],
      primaryColor: Color(0xFFC2410C),
      secondaryColor: Color(0xFFEA580C),
    ),
    IranianBankInfo(
      id: 'refah',
      nameFa: 'بانک رفاه کارگران',
      nameEn: 'Refah Bank',
      cardPrefixes: ['589463'],
      ibanBankCodes: ['013'],
      primaryColor: Color(0xFF0F766E),
      secondaryColor: Color(0xFF0D9488),
    ),
    IranianBankInfo(
      id: 'saman',
      nameFa: 'بانک سامان',
      nameEn: 'Saman Bank',
      cardPrefixes: ['621986'],
      ibanBankCodes: ['056'],
      primaryColor: Color(0xFF075985),
      secondaryColor: Color(0xFF0EA5E9),
    ),
    IranianBankInfo(
      id: 'pasargad',
      nameFa: 'بانک پاسارگاد',
      nameEn: 'Bank Pasargad',
      cardPrefixes: ['502229', '639347'],
      ibanBankCodes: ['057'],
      primaryColor: Color(0xFF92400E),
      secondaryColor: Color(0xFFD97706),
    ),
    IranianBankInfo(
      id: 'parsian',
      nameFa: 'بانک پارسیان',
      nameEn: 'Parsian Bank',
      cardPrefixes: ['622106', '639194', '627884'],
      ibanBankCodes: ['054'],
      primaryColor: Color(0xFF78350F),
      secondaryColor: Color(0xFFB45309),
    ),
    IranianBankInfo(
      id: 'enbank',
      nameFa: 'بانک اقتصاد نوین',
      nameEn: 'EN Bank',
      cardPrefixes: ['627412'],
      ibanBankCodes: ['055'],
      primaryColor: Color(0xFF5B21B6),
      secondaryColor: Color(0xFF7C3AED),
    ),
    IranianBankInfo(
      id: 'karafarin',
      nameFa: 'بانک کارآفرین',
      nameEn: 'Karafarin Bank',
      cardPrefixes: ['627488', '502910'],
      ibanBankCodes: ['053'],
      primaryColor: Color(0xFF115E59),
      secondaryColor: Color(0xFF14B8A6),
    ),
    IranianBankInfo(
      id: 'sina',
      nameFa: 'بانک سینا',
      nameEn: 'Sina Bank',
      cardPrefixes: ['639346'],
      ibanBankCodes: ['059'],
      primaryColor: Color(0xFF1D4ED8),
      secondaryColor: Color(0xFF3B82F6),
    ),
    IranianBankInfo(
      id: 'sarmayeh',
      nameFa: 'بانک سرمایه',
      nameEn: 'Sarmayeh Bank',
      cardPrefixes: ['639607'],
      ibanBankCodes: ['058'],
      primaryColor: Color(0xFF3730A3),
      secondaryColor: Color(0xFF6366F1),
    ),
    IranianBankInfo(
      id: 'shahr',
      nameFa: 'بانک شهر',
      nameEn: 'Shahr Bank',
      cardPrefixes: ['504706', '502806'],
      ibanBankCodes: ['061'],
      primaryColor: Color(0xFF9F1239),
      secondaryColor: Color(0xFFE11D48),
    ),
    IranianBankInfo(
      id: 'day',
      nameFa: 'بانک دی',
      nameEn: 'Bank Day',
      cardPrefixes: ['502938'],
      ibanBankCodes: ['066'],
      primaryColor: Color(0xFF0F766E),
      secondaryColor: Color(0xFF2DD4BF),
    ),
    IranianBankInfo(
      id: 'tourism',
      nameFa: 'بانک گردشگری',
      nameEn: 'Tourism Bank',
      cardPrefixes: ['505416'],
      ibanBankCodes: ['064'],
      primaryColor: Color(0xFF0369A1),
      secondaryColor: Color(0xFF38BDF8),
    ),
    IranianBankInfo(
      id: 'iranzamin',
      nameFa: 'بانک ایران‌زمین',
      nameEn: 'Iran Zamin Bank',
      cardPrefixes: ['505785'],
      ibanBankCodes: ['069'],
      primaryColor: Color(0xFF3F6212),
      secondaryColor: Color(0xFF65A30D),
    ),
    IranianBankInfo(
      id: 'middle_east',
      nameFa: 'بانک خاورمیانه',
      nameEn: 'Middle East Bank',
      cardPrefixes: ['585947', '505809'],
      ibanBankCodes: ['078'],
      primaryColor: Color(0xFF1E293B),
      secondaryColor: Color(0xFF475569),
    ),
    IranianBankInfo(
      id: 'ayandeh',
      nameFa: 'بانک آینده',
      nameEn: 'Ayandeh Bank',
      cardPrefixes: ['636214'],
      ibanBankCodes: ['062'],
      primaryColor: Color(0xFF7C2D12),
      secondaryColor: Color(0xFFD97706),
    ),
    IranianBankInfo(
      id: 'mehr_iran',
      nameFa: 'بانک قرض‌الحسنه مهر ایران',
      nameEn: 'Mehr Iran Bank',
      cardPrefixes: ['606373'],
      ibanBankCodes: ['060'],
      primaryColor: Color(0xFF047857),
      secondaryColor: Color(0xFF10B981),
    ),
    IranianBankInfo(
      id: 'resalat',
      nameFa: 'بانک قرض‌الحسنه رسالت',
      nameEn: 'Resalat Bank',
      cardPrefixes: ['504172'],
      ibanBankCodes: ['070'],
      primaryColor: Color(0xFF0E7490),
      secondaryColor: Color(0xFF06B6D4),
    ),
    IranianBankInfo(
      id: 'post_bank',
      nameFa: 'پست بانک ایران',
      nameEn: 'Post Bank of Iran',
      cardPrefixes: ['627760'],
      ibanBankCodes: ['021'],
      primaryColor: Color(0xFF065F46),
      secondaryColor: Color(0xFF059669),
    ),
    IranianBankInfo(
      id: 'tose_taavon',
      nameFa: 'بانک توسعه تعاون',
      nameEn: 'Tosee Taavon Bank',
      cardPrefixes: ['502908'],
      ibanBankCodes: ['022'],
      primaryColor: Color(0xFF15803D),
      secondaryColor: Color(0xFF22C55E),
    ),
    IranianBankInfo(
      id: 'edbi',
      nameFa: 'بانک توسعه صادرات',
      nameEn: 'Export Development Bank',
      cardPrefixes: ['627648', '207177'],
      ibanBankCodes: ['020'],
      primaryColor: Color(0xFF1E3A8A),
      secondaryColor: Color(0xFF3B82F6),
    ),
    IranianBankInfo(
      id: 'sanat_madan',
      nameFa: 'بانک صنعت و معدن',
      nameEn: 'Bank of Industry & Mine',
      cardPrefixes: ['627961'],
      ibanBankCodes: ['011'],
      primaryColor: Color(0xFF334155),
      secondaryColor: Color(0xFF64748B),
    ),
    IranianBankInfo(
      id: 'markazi',
      nameFa: 'بانک مرکزی ایران',
      nameEn: 'Central Bank of Iran',
      cardPrefixes: ['636795'],
      ibanBankCodes: ['010'],
      primaryColor: Color(0xFF1E293B),
      secondaryColor: Color(0xFF64748B),
    ),
    IranianBankInfo(
      id: 'melal',
      nameFa: 'مؤسسه اعتباری ملل',
      nameEn: 'Melal Credit Institution',
      cardPrefixes: ['606256'],
      ibanBankCodes: ['075'],
      primaryColor: Color(0xFF1D4ED8),
      secondaryColor: Color(0xFF60A5FA),
    ),
    IranianBankInfo(
      id: 'noor',
      nameFa: 'مؤسسه اعتباری نور',
      nameEn: 'Noor Credit Institution',
      cardPrefixes: ['507677'],
      ibanBankCodes: ['080'],
      primaryColor: Color(0xFF0F766E),
      secondaryColor: Color(0xFF14B8A6),
    ),
    // Legacy merged Sepah BINs so older cards still resolve cleanly
    IranianBankInfo(
      id: 'ansar',
      nameFa: 'بانک انصار (سپه)',
      nameEn: 'Ansar Bank (Sepah)',
      cardPrefixes: ['627381'],
      ibanBankCodes: ['063'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFB45309),
    ),
    IranianBankInfo(
      id: 'ghavamin',
      nameFa: 'بانک قوامین (سپه)',
      nameEn: 'Ghavamin Bank (Sepah)',
      cardPrefixes: ['639599'],
      ibanBankCodes: ['052'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFEA580C),
    ),
    IranianBankInfo(
      id: 'hekmat',
      nameFa: 'بانک حکمت ایرانیان (سپه)',
      nameEn: 'Hekmat Bank (Sepah)',
      cardPrefixes: ['636949'],
      ibanBankCodes: ['065'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFD97706),
    ),
    IranianBankInfo(
      id: 'mehr_eqtesad',
      nameFa: 'بانک مهر اقتصاد (سپه)',
      nameEn: 'Mehr Eghtesad (Sepah)',
      cardPrefixes: ['639370'],
      ibanBankCodes: ['079'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFCA8A04),
    ),
    IranianBankInfo(
      id: 'kosar',
      nameFa: 'مؤسسه کوثر (سپه)',
      nameEn: 'Kosar (Sepah)',
      cardPrefixes: ['505801'],
      ibanBankCodes: ['073'],
      primaryColor: Color(0xFF7F1D1D),
      secondaryColor: Color(0xFFB45309),
    ),
  ];

  /// Detects an Iranian bank from its card number (6 or 8 leading digits).
  static IranianBankInfo? detectBankFromCard(String? cardNumber) {
    final digits = normalizeCardNumber(cardNumber);
    if (digits.length < 6) return null;

    IranianBankInfo? bestMatch;
    int bestPrefixLen = 0;

    for (final bank in banks) {
      for (final prefix in bank.cardPrefixes) {
        if (digits.startsWith(prefix) && prefix.length > bestPrefixLen) {
          bestMatch = bank;
          bestPrefixLen = prefix.length;
        }
      }
    }
    return bestMatch;
  }

  /// Detects an Iranian bank from an IBAN / Sheba (`IR` + 2 check digits + 3-digit bank code).
  static IranianBankInfo? detectBankFromIban(String? iban) {
    final normalized = normalizeIban(iban);
    // Need 'IR' + 2 check digits + 3 bank code digits = 7 characters minimum.
    if (normalized.length < 7 || !normalized.startsWith('IR')) return null;
    final bankCode = normalized.substring(4, 7);
    for (final bank in banks) {
      if (bank.ibanBankCodes.contains(bankCode)) {
        return bank;
      }
    }
    return null;
  }

  /// Detects an Iranian bank using card BIN first, then IBAN bank code, then bank name match.
  static IranianBankInfo? detectBank({
    String? cardNumber,
    String? iban,
    String? bankName,
  }) {
    final byCard = detectBankFromCard(cardNumber);
    if (byCard != null) return byCard;

    final byIban = detectBankFromIban(iban);
    if (byIban != null) return byIban;

    if (bankName != null && bankName.trim().isNotEmpty) {
      final q = bankName.trim().toLowerCase();
      for (final bank in banks) {
        if (bank.nameFa.toLowerCase().contains(q) ||
            q.contains(bank.nameFa.toLowerCase()) ||
            bank.nameEn.toLowerCase().contains(q)) {
          return bank;
        }
      }
    }
    return null;
  }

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
