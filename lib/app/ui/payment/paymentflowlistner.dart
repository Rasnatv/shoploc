// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:shoploc/app/ui/payment/paymentwebscreenui.dart';
// import '../../bloc/payment/payment_bloc.dart';
// import '../../bloc/payment/payment_event.dart';
// import '../../bloc/payment/payment_state.dart';
// import '../../core/theme/app_colors.dart';
// import '../../router/app_router.dart';
// import '../../widgets/appsnackbar.dart';
//
// class PaymentFlowListener extends StatelessWidget {
//   final PaymentBloc bloc;
//   final Widget child;
//   const PaymentFlowListener({super.key, required this.bloc, required this.child});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<PaymentBloc, PaymentState>(
//       bloc: bloc,
//       listener: _onState,
//       child: Stack(
//         children: [
//           child,
//           BlocBuilder<PaymentBloc, PaymentState>(
//             bloc: bloc,
//             builder: (context, state) {
//               final busy =
//                   state is PaymentPlacingState || state is PaymentVerifyingState;
//               if (!busy) return const SizedBox.shrink();
//               return Positioned.fill(
//                 child: Container(
//                   color: Colors.black45,
//                   alignment: Alignment.center,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//                     decoration: BoxDecoration(
//                       color: AppColors.surface,
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const CircularProgressIndicator(),
//                         const SizedBox(height: 14),
//                         Text(
//                           state is PaymentVerifyingState
//                               ? 'Confirming your payment...'
//                               : 'Placing your order...',
//                           style: const TextStyle(
//                               decoration: TextDecoration.none,
//                               fontSize: 14,
//                               color: AppColors.textPrimary,
//                               fontWeight: FontWeight.w500),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Home first, then Orders on top of it -> Orders shows the back arrow
//   /// and Back goes to Home. (context.go(orders) alone leaves no screen to
//   /// go back to.)
//   void _openOrders(BuildContext context) {
//     final router = GoRouter.of(context); // keep it: this screen is removed by go()
//     router.go(AppRouter.home);
//     router.push(AppRouter.orders);
//   }
//
//   Future<void> _onState(BuildContext context, PaymentState s) async {
//     if (s is PaymentRedirectState) {
//       final userLeft = await Navigator.of(context).push<bool>(
//         MaterialPageRoute<bool>(
//           builder: (_) => PaymentWebViewScreen(
//               paymentUrl: s.paymentUrl, orderId: s.orderId),
//         ),
//       );
//       // back from the payment page (auto or manual) -> ask the server
//       if (bloc.isClosed) return;
//       bloc.add(VerifyPaymentEvent(s.orderId, userLeft: userLeft ?? false));
//     } else if (s is PaymentSuccessState) {
//       AppSnackbar.success(s.isCod ? 'Order placed successfully.' : s.message);
//       _openOrders(context);
//     } else if (s is PaymentFailedState) {
//       await _dialog(
//         context,
//         title: 'Payment failed',
//         message: s.message,
//         primary: s.canRetry ? 'Try again' : null,
//         onPrimary: () => bloc.add(RetryPaymentEvent(s.orderId)),
//       );
//     } else if (s is PaymentPendingState && s.userLeft) {
//       // customer closed the payment page and nothing was paid
//       await _dialog(
//         context,
//         title: 'Payment not completed',
//         message: 'You closed the payment page before paying.\n\n'
//             'If money was deducted, it is confirmed automatically or '
//             'refunded by your bank.',
//         primary: 'Pay again',
//         onPrimary: () => bloc.add(RetryPaymentEvent(s.orderId)),
//         secondary: 'Close',
//       );
//     } else if (s is PaymentPendingState) {
//       await _dialog(
//         context,
//         title: 'Payment not confirmed yet',
//         message: '${s.message}\n\nIf money was deducted it is confirmed '
//             'automatically or refunded by your bank. You can also check My Orders.',
//         primary: 'Check again',
//         onPrimary: () => bloc.add(VerifyPaymentEvent(s.orderId)),
//         secondary: 'My Orders',
//         onSecondary: () => _openOrders(context),
//       );
//     } else if (s is PaymentErrorState) {
//       AppSnackbar.error(s.errorMessage);
//     }
//   }
//
//   Future<void> _dialog(
//       BuildContext context, {
//         required String title,
//         required String message,
//         String? primary,
//         VoidCallback? onPrimary,
//         String? secondary,
//         VoidCallback? onSecondary,
//       }) {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Text(title),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(ctx).pop();
//               onSecondary?.call();
//             },
//             child: Text(secondary ?? 'Close'),
//           ),
//           if (primary != null)
//             TextButton(
//               onPressed: () {
//                 Navigator.of(ctx).pop();
//                 onPrimary?.call();
//               },
//               child: Text(primary,
//                   style: const TextStyle(
//                       color: AppColors.primary, fontWeight: FontWeight.w700)),
//             ),
//         ],
//       ),
//     );
//   }
// }
//
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shoploc/app/ui/payment/paymentwebscreenui.dart';
import '../../bloc/payment/payment_bloc.dart';
import '../../bloc/payment/payment_event.dart';
import '../../bloc/payment/payment_state.dart';
import '../../core/theme/app_colors.dart';
import '../../router/app_router.dart';
import '../../widgets/appsnackbar.dart';

class PaymentFlowListener extends StatelessWidget {
  final PaymentBloc bloc;
  final Widget child;
  const PaymentFlowListener({super.key, required this.bloc, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentBloc, PaymentState>(
      bloc: bloc,
      listener: _onState,
      child: Stack(
        children: [
          child,
          BlocBuilder<PaymentBloc, PaymentState>(
            bloc: bloc,
            builder: (context, state) {
              final busy =
                  state is PaymentPlacingState || state is PaymentVerifyingState;
              if (!busy) return const SizedBox.shrink();
              return Positioned.fill(
                child: Container(
                  color: Colors.black45,
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 14),
                        Text(
                          state is PaymentVerifyingState
                              ? 'Confirming your payment...'
                              : 'Placing your order...',
                          style: const TextStyle(
                              decoration: TextDecoration.none,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Home first, then Orders on top of it -> Orders shows the back arrow
  /// and Back goes to Home. (context.go(orders) alone leaves no screen to
  /// go back to.)
  void _openOrders(BuildContext context) {
    final router = GoRouter.of(context); // keep it: this screen is removed by go()
    router.go(AppRouter.home);
    router.push(AppRouter.orders);
  }

  Future<void> _onState(BuildContext context, PaymentState s) async {
    if (s is PaymentRedirectState) {
      // The web view screen shows its own result screen (success / failed /
      // cancelled / pending) and then pops back to the first route.
      // So there is NOTHING more to verify here -> no extra status calls.
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PaymentWebViewScreen(
              paymentUrl: s.paymentUrl, orderId: s.orderId),
        ),
      );
      // Bloc may already be closed (checkout screen was popped).
      if (!bloc.isClosed) bloc.add(const ResetPaymentEvent());
    } else if (s is PaymentSuccessState) {
      AppSnackbar.success(s.isCod ? 'Order placed successfully.' : s.message);
      _openOrders(context);
    } else if (s is PaymentFailedState) {
      await _dialog(
        context,
        title: 'Payment failed',
        message: s.message,
        primary: s.canRetry ? 'Try again' : null,
        onPrimary: () => bloc.add(RetryPaymentEvent(s.orderId)),
      );
    } else if (s is PaymentPendingState && s.userLeft) {
      await _dialog(
        context,
        title: 'Payment not completed',
        message: 'You closed the payment page before paying.\n\n'
            'If money was deducted, it is confirmed automatically or '
            'refunded by your bank.',
        primary: 'Pay again',
        onPrimary: () => bloc.add(RetryPaymentEvent(s.orderId)),
        secondary: 'Close',
      );
    } else if (s is PaymentPendingState) {
      await _dialog(
        context,
        title: 'Payment not confirmed yet',
        message: '${s.message}\n\nIf money was deducted it is confirmed '
            'automatically or refunded by your bank. You can also check My Orders.',
        primary: 'Check again',
        onPrimary: () => bloc.add(VerifyPaymentEvent(s.orderId)),
        secondary: 'My Orders',
        onSecondary: () => _openOrders(context),
      );
    } else if (s is PaymentErrorState) {
      AppSnackbar.error(s.errorMessage);
    }
  }

  Future<void> _dialog(
      BuildContext context, {
        required String title,
        required String message,
        String? primary,
        VoidCallback? onPrimary,
        String? secondary,
        VoidCallback? onSecondary,
      }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onSecondary?.call();
            },
            child: Text(secondary ?? 'Close'),
          ),
          if (primary != null)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onPrimary?.call();
              },
              child: Text(primary,
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}