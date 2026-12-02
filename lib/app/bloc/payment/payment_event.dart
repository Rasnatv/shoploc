
import '../../data/models/paymentmodel.dart';

abstract class PaymentEvent {
  const PaymentEvent();
}

class PlaceOrderEvent extends PaymentEvent {
  final PlaceOrderRequest request;
  const PlaceOrderEvent(this.request);
}

class VerifyPaymentEvent extends PaymentEvent {
  final int orderId;

  /// true when the customer closed the payment page -> one quick check only
  final bool userLeft;
  const VerifyPaymentEvent(this.orderId, {this.userLeft = false});
}

class RetryPaymentEvent extends PaymentEvent {
  final int orderId;
  const RetryPaymentEvent(this.orderId);
}

class ResetPaymentEvent extends PaymentEvent {
  const ResetPaymentEvent();
}
