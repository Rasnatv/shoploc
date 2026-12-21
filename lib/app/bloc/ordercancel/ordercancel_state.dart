import '../../data/models/ordersmodel.dart';

abstract class OrderCancelState {
  const OrderCancelState();
}

class OrderCancelInitialState extends OrderCancelState {
  const OrderCancelInitialState();
}

class OrderCancelLoadingState extends OrderCancelState {
  const OrderCancelLoadingState();
}

class OrderCancelSuccessState extends OrderCancelState {
  final OrderCancelResponse response;
  const OrderCancelSuccessState(this.response);
}

class OrderCancelFailureState extends OrderCancelState {
  final String errorMessage;
  const OrderCancelFailureState(this.errorMessage);
}