

abstract class PaymentState {
  const PaymentState();
}

class PaymentInitialState extends PaymentState {
  const PaymentInitialState();
}

class PaymentPlacingState extends PaymentState {
  const PaymentPlacingState();
}

class PaymentRedirectState extends PaymentState {
  final int orderId;
  final String orderNumber;
  final String paymentUrl;
  const PaymentRedirectState({
    required this.orderId,
    required this.orderNumber,
    required this.paymentUrl,
  });
}

class PaymentVerifyingState extends PaymentState {
  final int orderId;
  const PaymentVerifyingState(this.orderId);
}

class PaymentSuccessState extends PaymentState {
  final int orderId;
  final String orderNumber;
  final bool isCod;
  final String message;
  const PaymentSuccessState({
    required this.orderId,
    required this.orderNumber,
    required this.isCod,
    required this.message,
  });
}

class PaymentFailedState extends PaymentState {
  final int orderId;
  final String message;
  final bool canRetry;
  const PaymentFailedState({
    required this.orderId,
    required this.message,
    required this.canRetry,
  });
}

class PaymentPendingState extends PaymentState {
  final int orderId;
  final String message;
  final bool userLeft;
  const PaymentPendingState({
    required this.orderId,
    required this.message,
    this.userLeft = false,
  });
}

class PaymentErrorState extends PaymentState {
  final String errorMessage;
  const PaymentErrorState({required this.errorMessage});
}
