// import 'dart:async';
// import 'dart:io';
// import 'package:android_intent_plus/android_intent.dart';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import '../../apiprovider/paymentprovider.dart';
// import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_text_style.dart';
// import '../../data/models/paymentmodel.dart';
// import '../../data/models/statemodel.dart';
// import 'payment_result_screen.dart';
//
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
//   static const List<String> _returnHosts = <String>['shoploc.in'];
//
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
//   String? _lastError;
//   String? _lastPayStatus;
//   String? _lastOrderStatus;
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
//           if (isMain) _lastError = err.description;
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
//   bool _isExternalLink(Uri uri) => !const [
//     'http',
//     'https',
//     'about',
//     'data',
//     'blob',
//     'file',
//   ].contains(uri.scheme);
//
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
//   bool _handleStatus(PaymentStatusResponse? s) {
//     if (s == null) return false;
//     _lastPayStatus = s.paymentStatus?.toString();
//     _lastOrderStatus = s.orderStatus?.toString();
//
//     if (s.isPaid) {
//       _showResult(PaymentResultType.success);
//       return true;
//     }
//     if (s.isFailed) {
//       _showResult(PaymentResultType.failed, reason: _failReason());
//       return true;
//     }
//     return false;
//   }
//
//   Future<void> _checkNow() async {
//     if (_closed || _checking || !mounted) return;
//     _checking = true;
//     try {
//       final res = await _provider.paymentStatusProvider(widget.orderId);
//       final s = res.payload<PaymentStatusResponse>();
//       debugPrint('SHOPLOC_PAY poll: payment_status="${s?.paymentStatus}" '
//           'order_status="${s?.orderStatus}" error="${res.errorText()}"');
//       _handleStatus(s);
//     } catch (_) {
//     } finally {
//       _checking = false;
//     }
//   }
//
//   Future<void> _finishPayment() async {
//     if (_closed || _finishing || !mounted) return;
//     _finishing = true;
//     setState(() {
//       _confirming = true;
//       _loading = false;
//     });
//
//     for (int i = 0; i < 5 && !_closed && mounted; i++) {
//       if (await _checkOnce()) return; // result screen already shown
//       await Future.delayed(const Duration(seconds: 2));
//     }
//
//     _showResult(
//       PaymentResultType.pending,
//       reason:
//       'We have not received a confirmation from the payment gateway yet. '
//           'If money was deducted, it will be updated shortly.',
//     );
//     _finishing = false;
//   }
//
//   Future<bool> _checkOnce() async {
//     try {
//       final res = await _provider.paymentStatusProvider(widget.orderId);
//       return _handleStatus(res.payload<PaymentStatusResponse>());
//     } catch (_) {
//       return false;
//     }
//   }
//
//   String _failReason() {
//     if (_lastError != null && _lastError!.isNotEmpty) return _lastError!;
//     if (_lastPayStatus != null) {
//       return 'Your bank or payment app reported: $_lastPayStatus';
//     }
//     return 'The payment was declined or not completed.';
//   }
//
//
//   Future<void> _showResult(PaymentResultType type, {String? reason}) async {
//     if (_closed || !mounted) return;
//     _closed = true;
//     _poll?.cancel();
//
//     final nav = Navigator.of(context);
//
//     await nav.push<void>(
//       MaterialPageRoute(
//         builder: (resultContext) => PaymentResultScreen(
//           type: type,
//           orderId: widget.orderId,
//           reason: reason,
//           paymentStatus: _lastPayStatus,
//           orderStatus: _lastOrderStatus,
//           onGoHome: () => Navigator.of(resultContext).pop(),
//         ),
//       ),
//     );
//
//     nav.popUntil((route) => route.isFirst);
//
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
//     if (leave != true || _closed || !mounted) return;
//
//     // Last check: maybe the user already paid
//     try {
//       final res = await _provider.paymentStatusProvider(widget.orderId);
//       if (_handleStatus(res.payload<PaymentStatusResponse>())) return;
//     } catch (_) {}
//
//     _showResult(
//       PaymentResultType.cancelled,
//       reason: 'You closed the payment page before the payment was completed.',
//     );
//   }
//
//   // ---------------------------------------------------------------------------
//   // UI
//   // ---------------------------------------------------------------------------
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
import 'payment_result_screen.dart';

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

  // ---- polling config ----
  static const Duration _fastGap = Duration(seconds: 3); // UPI app involved
  static const Duration _slowGap1 = Duration(seconds: 8); // first few polls
  static const Duration _slowGap2 = Duration(seconds: 15); // after that
  static const Duration _fastWindow = Duration(minutes: 3);
  static const Duration _maxPollTime = Duration(minutes: 10);

  final PaymentProvider _provider = PaymentProvider();
  late final WebViewController _c;

  Timer? _poll;
  final DateTime _startedAt = DateTime.now();
  DateTime? _fastUntil;
  int _pollCount = 0;

  bool _loading = true;
  bool _closed = false;
  bool _checking = false;
  bool _finishing = false;
  bool _leftOurSite = false;
  bool _upiOpened = false;
  bool _confirming = false;

  String? _lastError;
  String? _lastPayStatus;
  String? _lastOrderStatus;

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
          if (isMain) _lastError = err.description;
          if (isMain && (_upiOpened || _leftOurSite)) {
            _finishPayment();
          }
        },
      ))
      ..loadRequest(Uri.parse(widget.paymentUrl));

    _schedulePoll();
  }

  // ---------------------------------------------------------------------------
  // Polling: slow while the user is typing card details, fast only while a
  // UPI app is open / just returned, stops after 10 minutes and in background.
  // ---------------------------------------------------------------------------
  Duration _nextGap() {
    final fast = _fastUntil != null && DateTime.now().isBefore(_fastUntil!);
    if (fast) return _fastGap;
    return _pollCount < 3 ? _slowGap1 : _slowGap2;
  }

  void _schedulePoll() {
    _poll?.cancel();
    if (_closed || _finishing || !mounted) return;
    if (DateTime.now().difference(_startedAt) > _maxPollTime) return;

    _poll = Timer(_nextGap(), () async {
      await _checkNow();
      _pollCount++;
      _schedulePoll();
    });
  }

  void _boostPolling() {
    _fastUntil = DateTime.now().add(_fastWindow);
    _schedulePoll();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_closed) return;
    if (state == AppLifecycleState.paused) {
      _poll?.cancel(); // no polling while app is in background
    } else if (state == AppLifecycleState.resumed) {
      if (_upiOpened && mounted) setState(() => _confirming = true);
      _checkNow();
      _schedulePoll();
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
    final isReturn =
        (_isOurSite(uri) && _leftOurSite) || _resultUrlHints.any(lower.contains);
    if (isReturn) {
      _finishPayment();
      return NavigationDecision.prevent;
    }

    return NavigationDecision.navigate;
  }

  /// Launch external UPI intent.
  Future<void> _launchExternalIntent(String url) async {
    _upiOpened = true;
    _boostPolling(); // UPI app is opening -> poll faster for a while
    try {
      if (Platform.isAndroid) {
        var data = url;
        String? package;

        // intent://host/path#Intent;scheme=upi;package=com.xxx;end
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('No UPI app found to handle this payment')),
        );
      }
    }
  }

  bool _handleStatus(PaymentStatusResponse? s) {
    if (s == null) return false;
    _lastPayStatus = s.paymentStatus.toString();
    _lastOrderStatus = s.orderStatus.toString();

    if (s.isPaid) {
      _showResult(PaymentResultType.success);
      return true;
    }
    if (s.isFailed) {
      _showResult(PaymentResultType.failed, reason: _failReason());
      return true;
    }
    return false;
  }

  Future<void> _checkNow() async {
    if (_closed || _checking || _finishing || !mounted) return;
    _checking = true;
    try {
      final res = await _provider.paymentStatusProvider(widget.orderId);
      final s = res?.payload<PaymentStatusResponse>();
      debugPrint('SHOPLOC_PAY poll: payment_status="${s?.paymentStatus}" '
          'order_status="${s?.orderStatus}"');
      _handleStatus(s);
    } catch (_) {
    } finally {
      _checking = false;
    }
  }

  Future<void> _finishPayment() async {
    if (_closed || _finishing || !mounted) return;
    _finishing = true;
    _poll?.cancel(); // the loop below does its own checks
    setState(() {
      _confirming = true;
      _loading = false;
    });

    for (int i = 0; i < 5 && !_closed && mounted; i++) {
      if (await _checkOnce()) return; // result screen already shown
      await Future.delayed(const Duration(seconds: 2));
    }

    _showResult(
      PaymentResultType.pending,
      reason:
      'We have not received a confirmation from the payment gateway yet. '
          'If money was deducted, it will be updated shortly.',
    );
    _finishing = false;
  }

  Future<bool> _checkOnce() async {
    try {
      final res = await _provider.paymentStatusProvider(widget.orderId);
      return _handleStatus(res?.payload<PaymentStatusResponse>());
    } catch (_) {
      return false;
    }
  }

  String _failReason() {
    if (_lastError != null && _lastError!.isNotEmpty) return _lastError!;
    if (_lastPayStatus != null) {
      return 'Your bank or payment app reported: $_lastPayStatus';
    }
    return 'The payment was declined or not completed.';
  }

  Future<void> _showResult(PaymentResultType type, {String? reason}) async {
    if (_closed || !mounted) return;
    _closed = true;
    _poll?.cancel();

    final nav = Navigator.of(context);

    await nav.push<void>(
      MaterialPageRoute(
        builder: (resultContext) => PaymentResultScreen(
          type: type,
          orderId: widget.orderId,
          reason: reason,
          paymentStatus: _lastPayStatus,
          orderStatus: _lastOrderStatus,
          onGoHome: () => Navigator.of(resultContext).pop(),
        ),
      ),
    );

    nav.popUntil((route) => route.isFirst);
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
    if (leave != true || _closed || !mounted) return;

    // Last check: maybe the user already paid
    try {
      final res = await _provider.paymentStatusProvider(widget.orderId);
      if (_handleStatus(res?.payload<PaymentStatusResponse>())) return;
    } catch (_) {}

    _showResult(
      PaymentResultType.cancelled,
      reason: 'You closed the payment page before the payment was completed.',
    );
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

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
            Text('Confirming your payment...', style: AppTextStyle.labelLarge),
            const SizedBox(height: 8),
            Text('Please wait, do not close the app.',
                style: AppTextStyle.caption),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _finishPayment,
              child: const Text('Check my order status'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _confirming = false;
                  _finishing = false;
                });
                _schedulePoll(); // resume polling on the payment page
              },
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