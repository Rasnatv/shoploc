abstract class OrderCancelEvent {
  const OrderCancelEvent();
}

class CancelOrderEvent extends OrderCancelEvent {
  final int orderId;
  final String reason;
  const CancelOrderEvent({required this.orderId, required this.reason});
}