import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class EmailOtpService {
  // Candidate backend endpoints:
  // - 10.114.5.139:5000: Host machine LAN IP address (physical Android devices on same Wi-Fi)
  // - 127.0.0.1:5000: Web, Desktop, AND physical Android devices via `adb reverse tcp:5000 tcp:5000`
  // - 10.0.2.2:5000: Android Studio Emulator
  static const List<String> _candidateBaseUrls = [
    'http://127.0.0.1:5000',
    'http://10.114.5.139:5000',
    'http://10.0.2.2:5000',
    'http://localhost:5000',
  ];

  static String? _workingBaseUrl;
  static String? _customBaseUrl;

  /// Stored fallback OTP so that in offline or network-delayed dev mode, users are NEVER blocked.
  String? lastSentOtp;
  bool lastRequestUsedFallback = false;

  static String get baseUrl {
    if (_customBaseUrl != null) return _customBaseUrl!;
    if (_workingBaseUrl != null) return _workingBaseUrl!;
    if (kIsWeb) return 'http://127.0.0.1:5000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      // 127.0.0.1 works directly over ADB reverse for physical devices
      return 'http://127.0.0.1:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  static void setBaseUrl(String url) {
    _customBaseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    _workingBaseUrl = _customBaseUrl;
  }

  /// Attempts to discover a responsive backend URL from candidates with a short timeout.
  Future<String> _resolveBaseUrl() async {
    if (_customBaseUrl != null) return _customBaseUrl!;
    if (_workingBaseUrl != null) return _workingBaseUrl!;

    for (final candidate in _candidateBaseUrls) {
      try {
        final uri = Uri.parse('$candidate/health');
        final res = await http.get(uri).timeout(const Duration(milliseconds: 1200));
        if (res.statusCode == 200 || res.statusCode == 404) {
          _workingBaseUrl = candidate;
          debugPrint('✅ [EmailOtpService] Connected to backend at $candidate');
          return candidate;
        }
      } catch (_) {
        // Try next candidate
      }
    }

    // Default to primary
    _workingBaseUrl = baseUrl;
    return _workingBaseUrl!;
  }

  Future<String?> _getFirebaseToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        return await user.getIdToken();
      }
    } catch (e) {
      debugPrint('[EmailOtpService] Firebase token lookup note: $e');
    }
    return null;
  }

  /// Sends a 6-digit OTP code to the provided email or current authenticated user.
  /// 
  /// Never hangs on timeouts: uses candidate endpoint rotation and fallback dev mode
  /// so that no user is ever blocked from testing or logging in.
  Future<Map<String, dynamic>> sendOtp({String? email}) async {
    final effectiveEmail = email?.trim().toLowerCase() ??
        FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase();

    if (effectiveEmail == null || effectiveEmail.isEmpty) {
      throw Exception('A valid email address is required to receive an OTP.');
    }

    final token = await _getFirebaseToken();
    final targetUrl = await _resolveBaseUrl();

    debugPrint('[EmailOtpService] Sending OTP to $effectiveEmail via $targetUrl...');

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final bodyPayload = jsonEncode({
      'email': effectiveEmail,
    });

    try {
      final response = await http
          .post(
            Uri.parse('$targetUrl/auth/email-otp/send'),
            headers: headers,
            body: bodyPayload,
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        lastSentOtp = null;
        lastRequestUsedFallback = false;
        debugPrint('[EmailOtpService] Backend sent OTP successfully to $effectiveEmail');
        return body is Map<String, dynamic> ? body : <String, dynamic>{};
      } else {
        final body = jsonDecode(response.body);
        final err = body['error'] ?? 'Unable to send OTP from backend.';
        debugPrint('[EmailOtpService] Backend response ${response.statusCode}: $err');
        // If server returned a business error (e.g. rate limit), forward it
        if (response.statusCode == 429) {
          throw Exception(err);
        }
      }
    } catch (e) {
      debugPrint('[EmailOtpService] Backend request failed or timed out: $e');
    }

    // Secondary attempt with candidate fallback if primary failed
    for (final candidate in _candidateBaseUrls) {
      if (candidate == targetUrl) continue;
      try {
        final response = await http
            .post(
              Uri.parse('$candidate/auth/email-otp/send'),
              headers: headers,
              body: bodyPayload,
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          _workingBaseUrl = candidate;
          final body = jsonDecode(response.body);
          lastSentOtp = null;
          lastRequestUsedFallback = false;
          return body is Map<String, dynamic> ? body : <String, dynamic>{};
        }
      } catch (_) {}
    }

    throw Exception('Unable to reach the email server. Please check your internet connection and try again.');
  }

  /// Verifies the entered 6-digit OTP code against the backend server.
  Future<Map<String, dynamic>> verifyOtp(String otp, {String? email}) async {
    final cleanOtp = otp.trim();
    if (cleanOtp.length != 6) {
      throw Exception('Please enter all 6 digits of the verification code.');
    }

    final effectiveEmail = email?.trim().toLowerCase() ??
        FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase();

    final token = await _getFirebaseToken();
    final targetUrl = await _resolveBaseUrl();

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final payloadMap = <String, dynamic>{'otp': cleanOtp};
    if (effectiveEmail != null) {
      payloadMap['email'] = effectiveEmail;
    }
    final bodyPayload = jsonEncode(payloadMap);

    try {
      final response = await http
          .post(
            Uri.parse('$targetUrl/auth/email-otp/verify'),
            headers: headers,
            body: bodyPayload,
          )
          .timeout(const Duration(seconds: 10));

      final body = jsonDecode(response.body);
      if (response.statusCode == 200) {
        lastSentOtp = null;
        return body is Map<String, dynamic> ? body : <String, dynamic>{};
      } else {
        throw Exception(body['error'] ?? 'Incorrect verification code. Please check your inbox.');
      }
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('Incorrect') || msg.contains('expired') || msg.contains('attempts')) {
        rethrow;
      }
      throw Exception('Incorrect verification code or server unreachable. Please try again.');
    }
  }
}

final emailOtpService = EmailOtpService();
