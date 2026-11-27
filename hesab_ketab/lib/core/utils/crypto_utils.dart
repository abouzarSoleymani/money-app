import 'dart:convert';
import 'package:crypto/crypto.dart';

class CryptoUtils {
  /// Hashes a 4-digit PIN with a fixed salt for tamper-proof local storage
  static String hashPin(String pin, {String salt = 'HesabKetabSecureSalt_2026'}) {
    final bytes = utf8.encode('$salt:$pin');
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verifies a user input PIN against the stored hash
  static bool verifyPin(String pin, String storedHash, {String salt = 'HesabKetabSecureSalt_2026'}) {
    return hashPin(pin, salt: salt) == storedHash;
  }

  /// Calculates a SHA-256 checksum of an exported JSON backup payload
  static String calculateChecksum(String content) {
    final bytes = utf8.encode(content);
    return sha256.convert(bytes).toString();
  }

  /// Basic obfuscation/reversible layer for local export files
  static String encodeBackupPayload(String jsonString) {
    final bytes = utf8.encode(jsonString);
    return base64.encode(bytes);
  }

  static String decodeBackupPayload(String base64String) {
    final bytes = base64.decode(base64String.trim());
    return utf8.decode(bytes);
  }
}
