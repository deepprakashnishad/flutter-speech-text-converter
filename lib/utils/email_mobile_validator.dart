import 'package:flutter/material.dart';

/// Validates username and returns processed value
///
/// Returns:
/// - Original email if valid email
/// - Mobile number with country code if valid mobile without country code
/// - Original mobile number if valid mobile with country code
/// - Original string if neither email nor valid mobile
String processUsername(String username) {
  // Trim whitespace from input
  final trimmedUsername = username.trim();

  // Check if it's a valid email
  if (_isValidEmail(trimmedUsername)) {
    return trimmedUsername;
  }

  // Check if it's a valid mobile number
  final mobileValidation = _validateMobileNumber(trimmedUsername);
  if (mobileValidation.isValid) {
    // If mobile is valid but doesn't have country code, append default
    if (!mobileValidation.hasCountryCode) {
      return '+91$trimmedUsername'; // Default to India (+91) code
    }
    return trimmedUsername;
  }

  // Return original if neither email nor valid mobile
  return username;
}

/// Checks if the string is a valid email address
bool _isValidEmail(String email) {
  // Simple email regex pattern
  const pattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  final regExp = RegExp(pattern);

  return regExp.hasMatch(email);
}

/// Mobile validation result container
class _MobileValidationResult {
  final bool isValid;
  final bool hasCountryCode;

  _MobileValidationResult(this.isValid, this.hasCountryCode);
}

/// Validates mobile number and returns validation result
_MobileValidationResult _validateMobileNumber(String mobile) {
  // Remove all non-digit characters
  final digitsOnly = mobile.replaceAll(RegExp(r'[^0-9+]'), '');

  // Check if it has a country code (starts with +)
  final hasCountryCode = digitsOnly.startsWith('+');

  // Check length based on whether it has country code
  if (hasCountryCode) {
    // With country code, we expect total length between 10-15 digits
    // (including country code but excluding the +)
    final numberPart = digitsOnly.substring(1);
    if (numberPart.length >= 8 && numberPart.length <= 14) {
      return _MobileValidationResult(true, true);
    }
  } else {
    // Without country code, expect 10 digits (for most countries)
    if (digitsOnly.length == 10 && RegExp(r'^[0-9]{10}$').hasMatch(digitsOnly)) {
      return _MobileValidationResult(true, false);
    }
  }

  return _MobileValidationResult(false, false);
}