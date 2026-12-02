
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/paymentprovider.dart';
import '../../core/utils/object_factory.dart';
import '../../data/models/paymentmodel.dart';
import '../../data/models/statemodel.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentProvider _provider;

  static const int _maxChecks = 6;
  static const Duration _checkGap = Duration(seconds: 2);

  String _orderNumber = '';

  PaymentBloc({PaymentProvider? provider})
      : _provider = provider ?? PaymentProvider(),
        super(const PaymentInitialState()) {
    on<PlaceOrderEvent>(_onPlace);
    on<VerifyPaymentEvent>(_onVerify);
    on<RetryPaymentEvent>(_onRetry);
    on<ResetPaymentEvent>((e, emit) => emit(const PaymentInitialState()));
  }

  bool get _loggedIn => ObjectFactory().prefs.isLoggedIn() ?? false;

  bool get _busy =>
      state is PaymentPlacingState || state is PaymentVerifyingState;

  Future<void> _onPlace(PlaceOrderEvent e, Emitter<PaymentState> emit) async {
    if (_busy) return; // blocks double taps -> no duplicate orders
    if (!_loggedIn) {
      emit(const PaymentErrorState(errorMessage: 'Please login to place an order.'));
      return;
    }
    emit(const PaymentPlacingState());

    final res = await _provider.placeOrderProvider(e.request);
    final order = res.payload<PlaceOrderResponse>();

    if (order == null) {
      emit(PaymentErrorState(
          errorMessage: res.errorText() ?? 'Could not place the order.'));
      return;
    }
    _orderNumber = order.orderNumber;

    final isOnline = e.request.paymentMethod == PaymentMethod.online;
    if (isOnline && order.needsPayment) {
      emit(PaymentRedirectState(
        orderId: order.orderId,
        orderNumber: order.orderNumber,
        paymentUrl: order.paymentUrl,
      ));
    } else if (isOnline) {
      emit(const PaymentErrorState(
          errorMessage: 'Payment link not received. Please check My Orders.'));
    } else {
      emit(PaymentSuccessState(
        orderId: order.orderId,
        orderNumber: order.orderNumber,
        isCod: true,
        message: order.message,
      ));
    }
  }

  Future<void> _onVerify(
      VerifyPaymentEvent e, Emitter<PaymentState> emit) async {
    emit(PaymentVerifyingState(e.orderId));

    PaymentStatusResponse? last;
    String? lastError;

    final checks = e.userLeft ? 1 : _maxChecks;
    for (var i = 0; i < checks; i++) {
      final res = await _provider.paymentStatusProvider(e.orderId);
      if (isClosed) return;
      final s = res.payload<PaymentStatusResponse>();

      if (s == null) {
        lastError = res.errorText();
        if (!_loggedIn) break;
      } else {
        last = s;
        lastError = null;
        if (s.isPaid) {
          emit(PaymentSuccessState(
            orderId: e.orderId,
            orderNumber: s.orderNumber.isNotEmpty ? s.orderNumber : _orderNumber,
            isCod: false,
            message: 'Payment successful. Your order is confirmed.',
          ));
          return;
        }
        if (s.isFailed) {
          emit(PaymentFailedState(
            orderId: e.orderId,
            message: s.message.isNotEmpty
                ? s.message
                : 'Payment failed. Any amount deducted is refunded by your bank.',
            canRetry: !s.isCancelled,
          ));
          return;
        }
      }
      if (i < checks - 1) await Future.delayed(_checkGap);
      if (isClosed) return;
    }

    emit(PaymentPendingState(
      userLeft: e.userLeft,
      orderId: e.orderId,
      message: lastError ??
          (last?.message.isNotEmpty == true
              ? last!.message
              : 'We have not received the payment confirmation yet.'),
    ));
  }

  Future<void> _onRetry(RetryPaymentEvent e, Emitter<PaymentState> emit) async {
    if (_busy) return;
    emit(const PaymentPlacingState());
    final res = await _provider.payLinkProvider(e.orderId);
    final url = res.payload<String>();
    if (url == null) {
      emit(PaymentErrorState(
          errorMessage: res.errorText() ?? 'Could not get the payment link.'));
      return;
    }
    emit(PaymentRedirectState(
        orderId: e.orderId, orderNumber: _orderNumber, paymentUrl: url));
  }
}

