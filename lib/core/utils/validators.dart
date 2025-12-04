import '../constants/app_constants.dart';

class Validators {
  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }
    
    if (value.trim().length < AppConstants.minNameLength) {
      return 'Nama minimal ${AppConstants.minNameLength} karakter';
    }
    
    if (value.trim().length > AppConstants.maxNameLength) {
      return 'Nama maksimal ${AppConstants.maxNameLength} karakter';
    }
    
    return null;
  }

  // Phone number validation
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor HP wajib diisi';
    }
    
    // Remove non-numeric characters
    final numericOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (numericOnly.length < AppConstants.minPhoneLength) {
      return 'Nomor HP minimal ${AppConstants.minPhoneLength} digit';
    }
    
    if (numericOnly.length > AppConstants.maxPhoneLength) {
      return 'Nomor HP maksimal ${AppConstants.maxPhoneLength} digit';
    }
    
    // Should start with 0 or +62
    if (!value.startsWith('0') && !value.startsWith('+62') && !value.startsWith('62')) {
      return 'Nomor HP harus diawali dengan 0 atau +62';
    }
    
    return null;
  }

  // Optional text validation (max length only)
  static String? validateOptionalText(String? value, {int maxLength = 500}) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    
    if (value.trim().length > maxLength) {
      return 'Maksimal $maxLength karakter';
    }
    
    return null;
  }

  // Plate number validation (optional but formatted)
  static String? validatePlateNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    
    // Indonesian plate format: 1-2 letters, 1-4 digits, 1-3 letters
    // Example: B 1234 XYZ
    final platePattern = RegExp(r'^[A-Z]{1,2}\s?\d{1,4}\s?[A-Z]{1,3}$');
    
    if (!platePattern.hasMatch(value.trim().toUpperCase())) {
      return 'Format plat tidak valid (contoh: B 1234 XYZ)';
    }
    
    return null;
  }
}
