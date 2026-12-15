//
// ///ANDROID AND IOS
// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/services.dart';
// import 'package:play_install_referrer/play_install_referrer.dart';
// import 'package:shoploc/app/core/utils/object_factory.dart';
//
// class ReferralService {
//   /// Prefix written to the clipboard by the iOS landing page.
//   static const String _iosPrefix = 'SHOPLOC_REF:';
//
//   /// Runs once per install. Android: Play install referrer. iOS: clipboard.
//   /// The Register screen then autofills the Referral Code field from Prefs.
//   static Future<void> captureInstallReferrer() async {
//     final prefs = ObjectFactory().prefs;
//     if (prefs.isReferrerChecked()) return;
//
//     try {
//       String? code;
//       if (Platform.isAndroid) {
//         final details = await PlayInstallReferrer.installReferrer;
//         code = _parse(details.installReferrer);
//         debugPrint('[Referral] android raw=${details.installReferrer} parsed=$code');
//       } else if (Platform.isIOS) {
//         code = await _readIosClipboard();
//         debugPrint('[Referral] ios parsed=$code');
//       } else {
//         return;
//       }
//
//       if (code != null && code.isNotEmpty) prefs.setReferralCode(code);
//       prefs.setReferrerChecked(true);
//     } catch (e) {
//       debugPrint('[Referral] failed: $e'); // retries on next launch
//     }
//   }
//
//   /// iOS 16+ shows an "Allow Paste" prompt. Only our own prefix is accepted,
//   /// anything else the user copied is ignored.
//   static Future<String?> _readIosClipboard() async {
//     final data = await Clipboard.getData(Clipboard.kTextPlain);
//     final text = data?.text?.trim();
//     if (text == null || !text.startsWith(_iosPrefix)) return null;
//
//     final code = text.substring(_iosPrefix.length).trim();
//     if (!RegExp(r'^[A-Za-z0-9_-]{1,32}$').hasMatch(code)) return null;
//
//     await Clipboard.setData(const ClipboardData(text: '')); // don't leave it behind
//     return code;
//   }
//
//   /// Supports "STAFF001" and "referral_code=STAFF001&utm_source=..."
//   static String? _parse(String? raw) {
//     if (raw == null || raw.trim().isEmpty) return null;
//     raw = raw.trim();
//
//     if (!raw.contains('=')) return raw;
//
//     try {
//       final p = Uri.splitQueryString(raw);
//       final code = p['referral_code'] ?? p['ref'] ?? p['code'];
//       return (code == null || code.trim().isEmpty) ? null : code.trim();
//     } catch (_) {
//       return null;
//     }
//   }
// }
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:shoploc/app/core/utils/object_factory.dart';

/// Captures the referral code that came with the install.
///
/// Android: Play Store install referrer (read once at splash).
/// iOS:     clipboard written by the landing page (read when the Register
///          screen opens, so the "Allow Paste" prompt has context).
class ReferralService {
  /// Prefix written to the clipboard by the iOS landing page.
  static const String _iosPrefix = 'SHOPLOC_REF:';

  static Future<void>? _running;

  /// Call from splash (fire and forget). Safe to call many times: the work
  /// runs once and every caller gets the same Future.
  static Future<void> captureInstallReferrer() =>
      _running ??= _captureAndroid();

  static Future<void> _captureAndroid() async {
    if (!Platform.isAndroid) return; // iOS is read on the Register screen
    final prefs = ObjectFactory().prefs;
    if (prefs.isReferrerChecked()) return;

    try {
      final details = await PlayInstallReferrer.installReferrer;
      final code = _parse(details.installReferrer);
      debugPrint(
          '[Referral] android raw=${details.installReferrer} parsed=$code');

      if (code != null && code.isNotEmpty) prefs.setReferralCode(code);
      prefs.setReferrerChecked(true);
    } catch (e) {
      debugPrint('[Referral] android failed: $e'); // retries on next launch
    }
  }

  /// Used by the Register screen. Returns the code to autofill, or null.
  /// Android: waits for the splash-time read to finish (no race).
  /// iOS:     reads the clipboard once.
  static Future<String?> loadForRegistration() async {
    final prefs = ObjectFactory().prefs;

    await captureInstallReferrer(); // Android: wait for it, iOS: no-op

    final saved = prefs.getReferralCode();
    if (saved != null && saved.isNotEmpty) return saved;

    if (Platform.isIOS && !prefs.isReferrerChecked()) {
      String? code;
      try {
        code = await _readIosClipboard();
        debugPrint('[Referral] ios parsed=$code');
      } catch (e) {
        debugPrint('[Referral] ios failed: $e');
      }
      if (code != null && code.isNotEmpty) prefs.setReferralCode(code);
      prefs.setReferrerChecked(true); // only one attempt, no repeated prompts
      return code;
    }
    return null;
  }

  /// iOS 16+ shows an "Allow Paste" prompt. Only our own prefix is accepted,
  /// anything else the user copied is ignored.
  static Future<String?> _readIosClipboard() async {
    // hasStrings does not trigger the paste prompt.
    if (!await Clipboard.hasStrings()) return null;

    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || !text.startsWith(_iosPrefix)) return null;

    final code = text.substring(_iosPrefix.length).trim();
    if (!RegExp(r'^[A-Za-z0-9_-]{1,32}$').hasMatch(code)) return null;

    await Clipboard.setData(const ClipboardData(text: '')); // don't leave it
    return code;
  }

  /// Supports "STAFF001" and "referral_code=STAFF001&utm_source=..."
  static String? _parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    raw = raw.trim();

    if (!raw.contains('=')) return raw;

    try {
      final p = Uri.splitQueryString(raw);
      final code = p['referral_code'] ?? p['ref'] ?? p['code'];
      return (code == null || code.trim().isEmpty) ? null : code.trim();
    } catch (_) {
      return null;
    }
    // "utm_source=google-play&utm_medium=organic" returns null, which is correct
  }
}