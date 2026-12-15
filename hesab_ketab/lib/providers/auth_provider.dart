import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import '../data/services/storage_service.dart';
import '../core/utils/crypto_utils.dart';

class AuthProvider extends ChangeNotifier {
  final StorageService _storageService;
  final LocalAuthentication _localAuth = LocalAuthentication();

  bool _isPinEnabled = false;
  String _pinHash = '';
  bool _isBiometricEnabled = false;
  bool _isLocked = false;
  String _enteredPin = '';

  AuthProvider(this._storageService) {
    _loadAuthSettings();
  }

  bool get isPinEnabled => _isPinEnabled;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isLocked => _isLocked;
  String get enteredPin => _enteredPin;

  void _loadAuthSettings() {
    final settings = _storageService.loadSettings();
    _isPinEnabled = settings['isPinEnabled'] as bool? ?? false;
    _pinHash = settings['pinHash'] as String? ?? '';
    _isBiometricEnabled = settings['isBiometricEnabled'] as bool? ?? false;
    _isLocked = _isPinEnabled;
    notifyListeners();
  }

  /// Reloads PIN/biometric preferences after restoring a backup without locking the active session.
  void reloadSettings() {
    final settings = _storageService.loadSettings();
    _isPinEnabled = settings['isPinEnabled'] as bool? ?? false;
    _pinHash = settings['pinHash'] as String? ?? '';
    _isBiometricEnabled = settings['isBiometricEnabled'] as bool? ?? false;
    notifyListeners();
  }

  void appendPinDigit(String digit) {
    if (_enteredPin.length < 4) {
      _enteredPin += digit;
      notifyListeners();
    }
  }

  void deletePinDigit() {
    if (_enteredPin.isNotEmpty) {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      notifyListeners();
    }
  }

  void clearEnteredPin() {
    _enteredPin = '';
    notifyListeners();
  }

  bool verifyAndUnlock() {
    if (!_isPinEnabled) {
      _isLocked = false;
      notifyListeners();
      return true;
    }
    if (CryptoUtils.verifyPin(_enteredPin, _pinHash)) {
      _isLocked = false;
      _enteredPin = '';
      notifyListeners();
      return true;
    } else {
      _enteredPin = '';
      notifyListeners();
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    if (!_isBiometricEnabled) return false;
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (!canCheck && !isSupported) return false;

      final didAuth = await _localAuth.authenticate(
        localizedReason: 'تأیید هویت با اثر انگشت یا چهره جهت ورود به حساب کتاب',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (didAuth) {
        _isLocked = false;
        _enteredPin = '';
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Biometrics exception: $e');
      return false;
    }
  }

  Future<bool> checkBiometricAvailability() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck || isSupported;
    } catch (_) {
      return false;
    }
  }

  void lockApp() {
    if (_isPinEnabled) {
      _isLocked = true;
      _enteredPin = '';
      notifyListeners();
    }
  }

  Future<void> setPin(String newPin) async {
    _pinHash = CryptoUtils.hashPin(newPin);
    _isPinEnabled = true;
    _isLocked = false;
    _enteredPin = '';
    await _persist();
    notifyListeners();
  }

  Future<void> removePin() async {
    _isPinEnabled = false;
    _pinHash = '';
    _isBiometricEnabled = false;
    _isLocked = false;
    _enteredPin = '';
    await _persist();
    notifyListeners();
  }

  Future<void> toggleBiometrics(bool enabled) async {
    _isBiometricEnabled = enabled;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final settings = _storageService.loadSettings();
    settings['isPinEnabled'] = _isPinEnabled;
    settings['pinHash'] = _pinHash;
    settings['isBiometricEnabled'] = _isBiometricEnabled;
    await _storageService.saveSettings(settings);
  }
}
