import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Service untuk mengelola PIN security
class PinService {
  static const String _pinKey = 'security_pin_hash';
  static const String _pinSetKey = 'pin_is_set';

  /// Check apakah PIN sudah diatur
  Future<bool> isPinSet() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pinSetKey) ?? false;
  }

  /// Setup PIN baru (first time)
  Future<void> setupPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final hashedPin = _hashPin(pin);
    
    await prefs.setString(_pinKey, hashedPin);
    await prefs.setBool(_pinSetKey, true);
  }

  /// Verify PIN
  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_pinKey);
    
    if (storedHash == null) {
      return false;
    }
    
    final hashedInput = _hashPin(pin);
    return hashedInput == storedHash;
  }

  /// Change PIN (requires old PIN verification)
  Future<bool> changePin(String oldPin, String newPin) async {
    // Verify old PIN first
    final isOldPinCorrect = await verifyPin(oldPin);
    if (!isOldPinCorrect) {
      return false;
    }

    // Set new PIN
    await setupPin(newPin);
    return true;
  }

  /// Reset PIN (removes PIN protection)
  /// WARNING: This should only be called after master password verification
  Future<void> resetPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.setBool(_pinSetKey, false);
  }

  /// Hash PIN using SHA-256
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Validate PIN format
  bool isValidPinFormat(String pin) {
    // PIN harus 4-6 digit angka
    if (pin.length < 4 || pin.length > 6) {
      return false;
    }
    
    // Harus semua angka
    return RegExp(r'^\d+$').hasMatch(pin);
  }
}
