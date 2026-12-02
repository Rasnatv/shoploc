// import 'dart:async';
// import 'dart:io';
//
// import 'package:android_intent_plus/android_intent.dart';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import '../../apiprovider/paymentprovider.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_text_style.dart';
// import '../../data/models/paymentmodel.dart';
// import '../../data/models/statemodel.dart';
//
// /// Opens the gateway page. It closes ITSELF (and returns to the app) when:
// ///  1. the server says the payment is paid / failed  (polled every 3 s), or
// ///  2. the gateway redirects back to our own website (shoploc.in) - that
// ///     redirect is intercepted and never loaded in the WebView, or
// ///  3. a page-load error happens after the user left our site / opened a
// ///     UPI app (no "lost connection" page is shown), or
// ///  4. the user taps close / back.
// /// The caller always verifies the payment status after this screen closes.
// ///
// /// UPI apps (upi://, gpay://, phonepe:// ...) are opened with
// /// AndroidIntent (android_intent_plus), same as the PayContributionScreen
// /// example.
// class PaymentWebViewScreen extends StatefulWidget {
//   final String paymentUrl;
//   final int orderId;
//   const PaymentWebViewScreen({
//     super.key,
//     required this.paymentUrl,
//     required this.orderId,
//   });
//
//   @override
//   State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
// }
//
// class _PaymentWebViewScreenState extends State<PaymentWebViewScreen>
//     with WidgetsBindingObserver {
//   /// Hosts of YOUR website. When the gateway sends the user back to one of
//   /// these (after the first page), the payment is finished -> go back to app.
//   static const List<String> _returnHosts = <String>['shoploc.in'];
//
//   /// Optional: parts of the result URL.
//   static const List<String> _resultUrlHints = <String>[
//     'payment/success',
//     'payment/failed',
//     'payment/failure',
//     'payment-success',
//     'payment-failed',
//     'payment/callback',
//     'payment/return',
//     'order/success',
//     'thank',
//   ];
//
//   static const Duration _pollGap = Duration(seconds: 3);
//
//   final PaymentProvider _provider = PaymentProvider();
//   late final WebViewController _c;
//   Timer? _poll;
//   bool _loading = true;
//   bool _closed = false;
//   bool _checking = false;
//   bool _finishing = false;
//   bool _leftOurSite = false;
//   bool _upiOpened = false;
//   bool _confirming = false;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _c = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(NavigationDelegate(
//         onPageStarted: (_) {
//           if (mounted && !_closed) setState(() => _loading = true);
//         },
//         onPageFinished: (url) {
//           if (mounted && !_closed) setState(() => _loading = false);
//           if (_looksLikeReturnPage(url)) _finishPayment();
//           _track(url);
//         },
//         onNavigationRequest: _onNavigation,
//         onWebResourceError: (err) {
//           if (_closed) return;
//           final isMain = err.isForMainFrame ?? true;
//           if (isMain && (_upiOpened || _leftOurSite)) {
//             _finishPayment();
//           }
//         },
//       ))
//       ..loadRequest(Uri.parse(widget.paymentUrl));
//
//     _poll = Timer.periodic(_pollGap, (_) => _checkNow());
//   }
//
//   /// Back from Google Pay / PhonePe etc. -> check the payment right away.
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed && !_closed) {
//       if (_upiOpened && mounted) setState(() => _confirming = true);
//       _checkNow();
//     }
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _poll?.cancel();
//     super.dispose();
//   }
//
//   bool _isOurSite(Uri u) {
//     final host = u.host.toLowerCase();
//     return _returnHosts.any((h) => host == h || host.endsWith('.$h'));
//   }
//
//   void _track(String url) {
//     final u = Uri.tryParse(url);
//     if (u == null || !(u.scheme == 'http' || u.scheme == 'https')) return;
//     if (!_isOurSite(u)) _leftOurSite = true;
//   }
//
//   bool _looksLikeReturnPage(String url) {
//     final u = Uri.tryParse(url);
//     if (u == null) return false;
//     if (_resultUrlHints.any(url.toLowerCase().contains)) return true;
//     return _isOurSite(u) && _leftOurSite;
//   }
//
//   /// UPI / wallet deep links: upi://, tez://, phonepe://, paytmmp://,
//   /// gpay://, intent:// ... (anything that is not a normal web scheme)
//   bool _isExternalLink(Uri uri) => !const [
//     'http',
//     'https',
//     'about',
//     'data',
//     'blob',
//     'file',
//   ].contains(uri.scheme);
//
//   /// Synchronous on purpose: an async callback that waits for the launch
//   /// can freeze the WebView on Android.
//   NavigationDecision _onNavigation(NavigationRequest r) {
//     if (_closed) return NavigationDecision.prevent;
//
//     final uri = Uri.tryParse(r.url);
//     if (uri == null) return NavigationDecision.navigate;
//
//     if (_isExternalLink(uri)) {
//       _launchExternalIntent(r.url);
//       return NavigationDecision.prevent;
//     }
//
//     final lower = r.url.toLowerCase();
//     final isReturn = (_isOurSite(uri) && _leftOurSite) ||
//         _resultUrlHints.any(lower.contains);
//     if (isReturn) {
//       _finishPayment();
//       return NavigationDecision.prevent;
//     }
//
//     return NavigationDecision.navigate;
//   }
//
//   /// Launch external UPI intent (same approach as the example screen).
//   Future<void> _launchExternalIntent(String url) async {
//     _upiOpened = true;
//     try {
//       if (Platform.isAndroid) {
//         var data = url;
//         String? package;
//
//         // intent://host/path#Intent;scheme=upi;package=com.xxx;end
//         if (url.startsWith('intent://')) {
//           final m = RegExp(r'intent://(.*?)#Intent;(.*)$').firstMatch(url);
//           if (m != null) {
//             final scheme =
//             RegExp(r'scheme=([^;]+)').firstMatch(m.group(2)!)?.group(1);
//             package =
//                 RegExp(r'package=([^;]+)').firstMatch(m.group(2)!)?.group(1);
//             data = '${scheme ?? 'https'}://${m.group(1)}';
//           }
//         }
//
//         await AndroidIntent(
//           action: 'action_view',
//           data: data,
//           package: package,
//         ).launch();
//       } else {
//         final u = Uri.parse(url);
//         if (await canLaunchUrl(u)) {
//           await launchUrl(u, mode: LaunchMode.externalApplication);
//         }
//       }
//     } catch (e) {
//       debugPrint('Error launching external intent: $e');
//       // Fallback to url_launcher
//       try {
//         final u = Uri.parse(url);
//         if (await canLaunchUrl(u)) {
//           await launchUrl(u, mode: LaunchMode.externalApplication);
//           return;
//         }
//       } catch (_) {}
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//               content: Text('No UPI app found to handle this payment')),
//         );
//       }
//     }
//   }
//
//   /// Asks the server. Paid or failed -> close and go back to the app.
//   Future<void> _checkNow() async {
//     if (_closed || _checking || !mounted) return;
//     _checking = true;
//     try {
//       final res = await _provider.paymentStatusProvider(widget.orderId);
//       final s = res.payload<PaymentStatusResponse>();
//       debugPrint('SHOPLOC_PAY poll: payment_status="${s?.paymentStatus}" '
//           'order_status="${s?.orderStatus}" error="${res.errorText()}"');
//       if (s != null && (s.isPaid || s.isFailed)) _close();
//     } catch (_) {
//       // ignore, next tick tries again
//     } finally {
//       _checking = false;
//     }
//   }
//
//   /// Payment finished (redirect / load error / return from UPI app).
//   Future<void> _finishPayment() async {
//     if (_closed || _finishing || !mounted) return;
//     _finishing = true;
//     setState(() {
//       _confirming = true;
//       _loading = false;
//     });
//
//     for (int i = 0; i < 5 && !_closed && mounted; i++) {
//       if (await _checkOnce()) return; // _close() already called
//       await Future.delayed(const Duration(seconds: 2));
//     }
//
//     // Still pending: go back anyway, the caller re-verifies the status.
//     _close();
//     _finishing = false;
//   }
//
//   Future<bool> _checkOnce() async {
//     try {
//       final res = await _provider.paymentStatusProvider(widget.orderId);
//       final s = res.payload<PaymentStatusResponse>();
//       if (s != null && (s.isPaid || s.isFailed)) {
//         _close();
//         return true;
//       }
//     } catch (_) {}
//     return false;
//   }
//
//   /// [byUser] = true when the customer pressed close/back.
//   void _close({bool byUser = false}) {
//     if (_closed || !mounted) return;
//     _closed = true;
//     _poll?.cancel();
//     Navigator.of(context).pop(byUser);
//   }
//
//   Future<void> _confirmExit() async {
//     if (_closed) return;
//     final leave = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text('Leave payment?'),
//         content: const Text(
//             'If you already paid, we will check the payment status now.'),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.of(ctx).pop(false),
//               child: const Text('Stay')),
//           TextButton(
//               onPressed: () => Navigator.of(ctx).pop(true),
//               child: const Text('Leave',
//                   style: TextStyle(color: AppColors.error))),
//         ],
//       ),
//     );
//     if (leave == true) _close(byUser: true);
//   }
//
//   Widget _confirmingView() {
//     return Positioned.fill(
//       child: Container(
//         color: AppColors.scaffoldBackground,
//         padding: const EdgeInsets.all(24),
//         alignment: Alignment.center,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const CircularProgressIndicator(),
//             const SizedBox(height: 20),
//             Text('Confirming your payment...',
//                 style: AppTextStyle.labelLarge),
//             const SizedBox(height: 8),
//             Text('Please wait, do not close the app.',
//                 style: AppTextStyle.caption),
//             const SizedBox(height: 24),
//             TextButton(
//               onPressed: _finishPayment,
//               child: const Text('Check my order status'),
//             ),
//             TextButton(
//               onPressed: () => setState(() {
//                 _confirming = false;
//                 _finishing = false;
//               }),
//               child: const Text('Back to payment page'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, _) {
//         if (!didPop) _confirmExit();
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.scaffoldBackground,
//         appBar: AppBar(
//           backgroundColor: AppColors.surface,
//           surfaceTintColor: Colors.transparent,
//           elevation: 0,
//           titleSpacing: 16,
//           title: Text('Secure Payment', style: AppTextStyle.appBarTitle),
//           leading: IconButton(
//               icon: const Icon(Icons.close_rounded), onPressed: _confirmExit),
//         ),
//         body: Stack(
//           children: [
//             WebViewWidget(controller: _c),
//             if (_loading && !_confirming)
//               const Center(child: CircularProgressIndicator()),
//             if (_confirming) _confirmingView(),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../apiprovider/paymentprovider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_style.dart';
import '../../data/models/paymentmodel.dart';
import '../../data/models/statemodel.dart';

/// Opens the gateway page. It closes ITSELF (and returns to the app) when:
///  1. the server says the payment is paid / failed  (polled every 3 s), or
///  2. the gateway redirects back to our own website (shoploc.in), or
///  3. the user comes back from a UPI app (Google Pay etc.) - the server
///     is asked for up to ~30 seconds, or
///  4. the user taps close / back.
/// The caller always verifies the payment status after this screen closes.
class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final int orderId;
  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.orderId,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen>
    with WidgetsBindingObserver {
  static const List<String> _returnHosts = <String>['shoploc.in'];

  static const List<String> _resultUrlHints = <String>[
    'payment/success',
    'payment/failed',
    'payment/failure',
    'payment-success',
    'payment-failed',
    'payment/callback',
    'payment/return',
    'order/success',
    'thank',
  ];

  static const Duration _pollGap = Duration(seconds: 3);

  /// How many times (2 s apart) we ask the server after returning.
  static const int _finishChecks = 15;

  final PaymentProvider _provider = PaymentProvider();
  late final WebViewController _c;
  Timer? _poll;
  bool _loading = true;
  bool _closed = false;
  bool _checking = false;
  bool _finishing = false;
  bool _leftOurSite = false;
  bool _upiOpened = false;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) {
          if (mounted && !_closed) setState(() => _loading = true);
        },
        onPageFinished: (url) {
          if (mounted && !_closed) setState(() => _loading = false);
          if (_looksLikeReturnPage(url)) _finishPayment();
          _track(url);
        },
        onNavigationRequest: _onNavigation,
        onWebResourceError: (err) {
          if (_closed) return;
          final isMain = err.isForMainFrame ?? true;
          if (!isMain) return;
          // Google Pay is open (or just returned): the WebView lost its
          // connection while in the background. Ignore it - the resume
          // handler below checks the payment with the server.
          if (_upiOpened) return;
          if (_leftOurSite) _finishPayment();
        },
      ))
      ..loadRequest(Uri.parse(widget.paymentUrl));

    _poll = Timer.periodic(_pollGap, (_) => _checkNow());
  }

  /// Back from Google Pay / PhonePe etc. -> confirm the payment.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_closed) {
      if (_upiOpened) {
        if (mounted) setState(() => _confirming = true);
        _finishPayment();
      } else {
        _checkNow();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  bool _isOurSite(Uri u) {
    final host = u.host.toLowerCase();
    return _returnHosts.any((h) => host == h || host.endsWith('.$h'));
  }

  void _track(String url) {
    final u = Uri.tryParse(url);
    if (u == null || !(u.scheme == 'http' || u.scheme == 'https')) return;
    if (!_isOurSite(u)) _leftOurSite = true;
  }

  bool _looksLikeReturnPage(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return false;
    if (_resultUrlHints.any(url.toLowerCase().contains)) return true;
    return _isOurSite(u) && _leftOurSite;
  }

  bool _isExternalLink(Uri uri) => !const [
    'http',
    'https',
    'about',
    'data',
    'blob',
    'file',
  ].contains(uri.scheme);

  NavigationDecision _onNavigation(NavigationRequest r) {
    if (_closed) return NavigationDecision.prevent;

    final uri = Uri.tryParse(r.url);
    if (uri == null) return NavigationDecision.navigate;

    if (_isExternalLink(uri)) {
      _launchExternalIntent(r.url);
      return NavigationDecision.prevent;
    }

    final lower = r.url.toLowerCase();
    final isReturn = (_isOurSite(uri) && _leftOurSite) ||
        _resultUrlHints.any(lower.contains);
    if (isReturn) {
      _finishPayment();
      return NavigationDecision.prevent;
    }

    return NavigationDecision.navigate;
  }

  /// Launch external UPI intent.
  Future<void> _launchExternalIntent(String url) async {
    _upiOpened = true;
    // hide the WebView right away so the "lost connection" page of the
    // background WebView is never visible
    if (mounted) setState(() => _confirming = true);
    try {
      if (Platform.isAndroid) {
        var data = url;
        String? package;

        if (url.startsWith('intent://')) {
          final m = RegExp(r'intent://(.*?)#Intent;(.*)$').firstMatch(url);
          if (m != null) {
            final scheme =
            RegExp(r'scheme=([^;]+)').firstMatch(m.group(2)!)?.group(1);
            package =
                RegExp(r'package=([^;]+)').firstMatch(m.group(2)!)?.group(1);
            data = '${scheme ?? 'https'}://${m.group(1)}';
          }
        }

        await AndroidIntent(
          action: 'action_view',
          data: data,
          package: package,
        ).launch();
      } else {
        final u = Uri.parse(url);
        if (await canLaunchUrl(u)) {
          await launchUrl(u, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      debugPrint('Error launching external intent: $e');
      try {
        final u = Uri.parse(url);
        if (await canLaunchUrl(u)) {
          await launchUrl(u, mode: LaunchMode.externalApplication);
          return;
        }
      } catch (_) {}
      // no UPI app opened -> show the payment page again
      _upiOpened = false;
      if (mounted) {
        setState(() => _confirming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('No UPI app found to handle this payment')),
        );
      }
    }
  }

  /// Asks the server. Paid or failed -> close and go back to the app.
  Future<void> _checkNow() async {
    if (_closed || _checking || !mounted) return;
    _checking = true;
    try {
      final res = await _provider.paymentStatusProvider(widget.orderId);
      final s = res?.payload<PaymentStatusResponse>();
      debugPrint('SHOPLOC_PAY poll: payment_status="${s?.paymentStatus}" '
          'order_status="${s?.orderStatus}" error="${res?.errorText()}"');
      if (s != null && (s.isPaid || s.isFailed)) _close();
    } catch (_) {
      // ignore, next tick tries again
    } finally {
      _checking = false;
    }
  }

  /// Payment finished (redirect / return from UPI app).
  Future<void> _finishPayment() async {
    if (_closed || _finishing || !mounted) return;
    _finishing = true;
    setState(() {
      _confirming = true;
      _loading = false;
    });

    for (int i = 0; i < _finishChecks && !_closed && mounted; i++) {
      if (await _checkOnce()) return; // _close() already called
      await Future.delayed(const Duration(seconds: 2));
    }

    // Still pending: go back anyway, the caller re-verifies the status.
    _close();
    _finishing = false;
  }

  Future<bool> _checkOnce() async {
    try {
      final res = await _provider.paymentStatusProvider(widget.orderId);
      final s = res?.payload<PaymentStatusResponse>();
      debugPrint('SHOPLOC_PAY finish-check: '
          'payment_status="${s?.paymentStatus}" error="${res?.errorText()}"');
      if (s != null && (s.isPaid || s.isFailed)) {
        _close();
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// [byUser] = true when the customer pressed close/back.
  void _close({bool byUser = false}) {
    if (_closed || !mounted) return;
    _closed = true;
    _poll?.cancel();
    Navigator.of(context).pop(byUser);
  }

  Future<void> _confirmExit() async {
    if (_closed) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Leave payment?'),
        content: const Text(
            'If you already paid, we will check the payment status now.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Stay')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Leave',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (leave == true) _close(byUser: true);
  }

  Widget _confirmingView() {
    return Positioned.fill(
      child: Container(
        color: AppColors.scaffoldBackground,
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text('Confirming your payment...',
                style: AppTextStyle.labelLarge),
            const SizedBox(height: 8),
            Text('Please wait, do not close the app.',
                style: AppTextStyle.caption),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _finishPayment,
              child: const Text('Check my order status'),
            ),
            TextButton(
              onPressed: () => setState(() {
                _confirming = false;
                _finishing = false;
                _upiOpened = false;
              }),
              child: const Text('Back to payment page'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 16,
          title: Text('Secure Payment', style: AppTextStyle.appBarTitle),
          leading: IconButton(
              icon: const Icon(Icons.close_rounded), onPressed: _confirmExit),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _c),
            if (_loading && !_confirming)
              const Center(child: CircularProgressIndicator()),
            if (_confirming) _confirmingView(),
          ],
        ),
      ),
    );
  }
}