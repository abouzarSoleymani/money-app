import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../../data/models/account_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import 'jalali_engine.dart';

/// Utilities for CSV transaction export, valid PDF 1.4 summary generation,
/// and PBKDF2-HMAC-SHA256 + AES-256-CTR + HMAC-SHA256 authenticated `.rkz` backups.
class ExportUtils {
  /// Generates UTF-8 BOM CSV for transactions so Excel opens Persian text cleanly.
  static String generateTransactionsCsv({
    required List<TransactionModel> transactions,
    required List<AccountModel> accounts,
    required List<CategoryModel> categories,
    required bool isJalali,
    required bool isPersian,
  }) {
    final buf = StringBuffer('\uFEFF');
    buf.writeln(isPersian
        ? 'تاریخ,نوع,مبلغ,دسته‌بندی,حساب,توضیحات'
        : 'Date,Type,Amount,Category,Account,Description');

    String esc(String v) => '"${v.replaceAll('"', '""')}"';

    for (final tx in transactions) {
      final dateStr = isJalali
          ? JalaliDate.fromDateTime(tx.date).formatShort()
          : '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}-${tx.date.day.toString().padLeft(2, '0')}';

      final typeStr = switch (tx.type) {
        TransactionType.expense => isPersian ? 'هزینه' : 'Expense',
        TransactionType.income => isPersian ? 'درآمد' : 'Income',
        TransactionType.transfer => isPersian ? 'انتقال' : 'Transfer',
        TransactionType.debtRepayment => isPersian ? 'تسویه بدهی' : 'Debt',
      };

      final cat = categories.where((c) => c.id == tx.categoryId).firstOrNull;
      final catName = cat?.name ?? tx.categoryId;
      final acc = accounts.where((a) => a.id == tx.accountId).firstOrNull;
      final accName = acc?.name ?? tx.accountId;
      final desc = tx.description ?? '';

      buf.writeln([
        esc(dateStr),
        esc(typeStr),
        tx.amount.toStringAsFixed(0),
        esc(catName),
        esc(accName),
        esc(desc),
      ].join(','));
    }
    return buf.toString();
  }

  /// Generates a valid single-page PDF 1.4 financial summary document using built-in Helvetica.
  static Uint8List generateSummaryPdf({
    required String title,
    required String periodLabel,
    required double totalIncome,
    required double totalExpense,
    required double netSavings,
    required double savingsRate,
    required String currencyCode,
    required List<MapEntry<String, double>> topCategories,
  }) {
    String pdfEscape(String s) {
      // Built-in Type1 Helvetica supports ASCII cleanly; transliterate/strip non-ASCII safely
      final asciiOnly = s.replaceAll(RegExp(r'[^\x20-\x7E]'), '?');
      return asciiOnly
          .replaceAll('\\', '\\\\')
          .replaceAll('(', '\\(')
          .replaceAll(')', '\\)');
    }

    final lines = <String>[
      'HesabKetab Financial Report',
      'Title: ${pdfEscape(title)}',
      'Period: ${pdfEscape(periodLabel)}',
      'Currency: ${pdfEscape(currencyCode)}',
      '----------------------------------------',
      'Total Income : ${totalIncome.toStringAsFixed(0)}',
      'Total Expense: ${totalExpense.toStringAsFixed(0)}',
      'Net Savings  : ${netSavings.toStringAsFixed(0)}',
      'Savings Rate : ${savingsRate.toStringAsFixed(1)}%',
      '----------------------------------------',
      'Top Expense Categories:',
      ...topCategories.take(12).map(
            (e) => ' - ${pdfEscape(e.key)}: ${e.value.toStringAsFixed(0)}',
          ),
    ];

    final contentBuf = StringBuffer('BT\n/F1 12 Tf\n50 760 Td\n18 TL\n');
    for (int i = 0; i < lines.length; i++) {
      final line = pdfEscape(lines[i]);
      if (i == 0) {
        contentBuf.writeln('($line) Tj');
      } else {
        contentBuf.writeln('T* ($line) Tj');
      }
    }
    contentBuf.writeln('ET');
    final streamStr = contentBuf.toString();
    final streamLen = utf8.encode(streamStr).length;

    final objects = <String>[
      '1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n',
      '2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n',
      '3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>\nendobj\n',
      '4 0 obj\n<< /Length $streamLen >>\nstream\n$streamStr\nendstream\nendobj\n',
      '5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
    ];

    final out = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(utf8.encode(out.toString()).length);
      out.write(obj);
    }
    final xrefPos = utf8.encode(out.toString()).length;
    out.writeln('xref');
    out.writeln('0 ${objects.length + 1}');
    out.writeln('0000000000 65535 f ');
    for (int i = 1; i <= objects.length; i++) {
      out.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    out.writeln('trailer');
    out.writeln('<< /Size ${objects.length + 1} /Root 1 0 R >>');
    out.writeln('startxref');
    out.writeln('$xrefPos');
    out.write('%%EOF');
    return Uint8List.fromList(utf8.encode(out.toString()));
  }

  /// Encrypts [plainJson] into an authenticated `.rkz` envelope using
  /// PBKDF2-HMAC-SHA256 (100,000 iterations) + AES-256-CTR + HMAC-SHA256.
  static String encryptBackupRkz(
    String plainJson,
    String passphrase, {
    int iterations = 100000,
  }) {
    final rng = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(16, (_) => rng.nextInt(256)));
    final iv = Uint8List.fromList(List<int>.generate(16, (_) => rng.nextInt(256)));

    final masterKey = _pbkdf2HmacSha256(
      utf8.encode(passphrase),
      salt,
      iterations,
      64, // 32 bytes encKey + 32 bytes macKey
    );
    final encKey = masterKey.sublist(0, 32);
    final macKey = masterKey.sublist(32, 64);

    final plainBytes = Uint8List.fromList(utf8.encode(plainJson));
    final cipherBytes = _aes256Ctr(encKey, iv, plainBytes);

    final macInput = <int>[...salt, ...iv, ...cipherBytes];
    final mac = Hmac(sha256, macKey).convert(macInput).bytes;

    return json.encode({
      'format': 'rkz-v1',
      'kdf': 'PBKDF2-SHA256',
      'iterations': iterations,
      'cipher': 'AES-256-CTR-HMAC-SHA256',
      'salt': base64Encode(salt),
      'iv': base64Encode(iv),
      'mac': base64Encode(mac),
      'ciphertext': base64Encode(cipherBytes),
    });
  }

  /// Decrypts and authenticates an `.rkz` envelope. Returns `null` if password is wrong or data was tampered.
  static String? decryptBackupRkz(String rkzContent, String passphrase) {
    try {
      final map = json.decode(rkzContent);
      if (map is! Map<String, dynamic> || map['format'] != 'rkz-v1') return null;

      final iterations = (map['iterations'] as num?)?.toInt() ?? 100000;
      if (iterations < 1000) return null;

      final salt = base64Decode(map['salt'] as String);
      final iv = base64Decode(map['iv'] as String);
      final expectedMac = base64Decode(map['mac'] as String);
      final cipherBytes = base64Decode(map['ciphertext'] as String);

      final masterKey = _pbkdf2HmacSha256(
        utf8.encode(passphrase),
        salt,
        iterations,
        64,
      );
      final encKey = masterKey.sublist(0, 32);
      final macKey = masterKey.sublist(32, 64);

      final actualMac = Hmac(sha256, macKey).convert([...salt, ...iv, ...cipherBytes]).bytes;
      if (!_constantTimeEquals(expectedMac, actualMac)) {
        return null;
      }

      final plainBytes = _aes256Ctr(encKey, iv, Uint8List.fromList(cipherBytes));
      return utf8.decode(plainBytes);
    } catch (_) {
      return null;
    }
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2HmacSha256(List<int> password, List<int> salt, int iterations, int keyLength) {
    final hmac = Hmac(sha256, password);
    final numBlocks = (keyLength + 31) ~/ 32;
    final out = BytesBuilder();

    for (int block = 1; block <= numBlocks; block++) {
      final blockBytes = Uint8List(4)
        ..[0] = (block >> 24) & 0xff
        ..[1] = (block >> 16) & 0xff
        ..[2] = (block >> 8) & 0xff
        ..[3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert([...salt, ...blockBytes]).bytes);
      final t = Uint8List.fromList(u);

      for (int i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (int j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      out.add(t);
    }
    return Uint8List.fromList(out.toBytes().sublist(0, keyLength));
  }

  static Uint8List _aes256Ctr(List<int> key, List<int> iv, Uint8List input) {
    final roundKeys = _expandAes256Key(key);
    final counter = Uint8List.fromList(iv.sublist(0, 16));
    final out = Uint8List(input.length);

    for (int offset = 0; offset < input.length; offset += 16) {
      final keystream = _aesEncryptBlock(counter, roundKeys);
      final blockLen = min(16, input.length - offset);
      for (int i = 0; i < blockLen; i++) {
        out[offset + i] = input[offset + i] ^ keystream[i];
      }
      // Increment 128-bit big-endian counter
      for (int i = 15; i >= 0; i--) {
        counter[i] = (counter[i] + 1) & 0xff;
        if (counter[i] != 0) break;
      }
    }
    return out;
  }

  static const List<int> _sBox = [
    0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
    0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
    0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
    0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
    0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
    0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
    0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
    0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
    0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
    0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
    0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
    0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
    0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
    0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
    0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
    0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16,
  ];

  static const List<int> _rCon = [0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40];

  static List<int> _expandAes256Key(List<int> key) {
    final w = List<int>.filled(60, 0);
    for (int i = 0; i < 8; i++) {
      w[i] = (key[4 * i] << 24) |
          (key[4 * i + 1] << 16) |
          (key[4 * i + 2] << 8) |
          key[4 * i + 3];
    }
    for (int i = 8; i < 60; i++) {
      var temp = w[i - 1];
      if (i % 8 == 0) {
        temp = ((temp << 8) | ((temp >> 24) & 0xff)) & 0xffffffff;
        temp = (_sBox[(temp >> 24) & 0xff] << 24) |
            (_sBox[(temp >> 16) & 0xff] << 16) |
            (_sBox[(temp >> 8) & 0xff] << 8) |
            _sBox[temp & 0xff];
        temp ^= (_rCon[(i ~/ 8) - 1] << 24);
      } else if (i % 8 == 4) {
        temp = (_sBox[(temp >> 24) & 0xff] << 24) |
            (_sBox[(temp >> 16) & 0xff] << 16) |
            (_sBox[(temp >> 8) & 0xff] << 8) |
            _sBox[temp & 0xff];
      }
      w[i] = (w[i - 8] ^ temp) & 0xffffffff;
    }
    return w;
  }

  static int _xtime(int x) => ((x << 1) ^ ((x & 0x80) != 0 ? 0x1b : 0)) & 0xff;

  static Uint8List _aesEncryptBlock(Uint8List input, List<int> w) {
    final s = Uint8List.fromList(input);

    void addRoundKey(int round) {
      for (int c = 0; c < 4; c++) {
        final rk = w[round * 4 + c];
        s[4 * c] ^= (rk >> 24) & 0xff;
        s[4 * c + 1] ^= (rk >> 16) & 0xff;
        s[4 * c + 2] ^= (rk >> 8) & 0xff;
        s[4 * c + 3] ^= rk & 0xff;
      }
    }

    addRoundKey(0);
    for (int round = 1; round <= 14; round++) {
      // SubBytes
      for (int i = 0; i < 16; i++) {
        s[i] = _sBox[s[i]];
      }
      // ShiftRows
      var t = s[1];
      s[1] = s[5];
      s[5] = s[9];
      s[9] = s[13];
      s[13] = t;

      t = s[2];
      s[2] = s[10];
      s[10] = t;
      t = s[6];
      s[6] = s[14];
      s[14] = t;

      t = s[15];
      s[15] = s[11];
      s[11] = s[7];
      s[7] = s[3];
      s[3] = t;

      // MixColumns (skipped on final round 14)
      if (round < 14) {
        for (int c = 0; c < 4; c++) {
          final i = 4 * c;
          final a0 = s[i], a1 = s[i + 1], a2 = s[i + 2], a3 = s[i + 3];
          final xorAll = a0 ^ a1 ^ a2 ^ a3;
          s[i] ^= xorAll ^ _xtime(a0 ^ a1);
          s[i + 1] ^= xorAll ^ _xtime(a1 ^ a2);
          s[i + 2] ^= xorAll ^ _xtime(a2 ^ a3);
          s[i + 3] ^= xorAll ^ _xtime(a3 ^ a0);
        }
      }
      addRoundKey(round);
    }
    return s;
  }
}
