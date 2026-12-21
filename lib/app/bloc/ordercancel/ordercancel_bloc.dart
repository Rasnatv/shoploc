import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/odersprovider.dart';
import '../../data/models/ordersmodel.dart';
import '../../data/models/statemodel.dart';
import '../myorders/myorders_state.dart';
import 'ordercancel_event.dart';
import 'ordercancel_state.dart';

class OrderCancelBloc extends Bloc<OrderCancelEvent, OrderCancelState> {
  final OrderProvider _provider;

  OrderCancelBloc({OrderProvider? provider})
      : _provider = provider ?? OrderProvider(),
        super(const OrderCancelInitialState()) {
    on<CancelOrderEvent>(_onCancel);
  }

  Future<void> _onCancel(
      CancelOrderEvent e, Emitter<OrderCancelState> emit) async {
    if (state is OrderCancelLoadingState) return; // block double tap
    emit(const OrderCancelLoadingState());
    try {
      final res = await _provider.cancelOrderProvider(
          orderId: e.orderId, reason: e.reason);
      final data = res.payload<OrderCancelResponse>();
      if (data == null) {
        emit(OrderCancelFailureState(
            res.errorText() ?? 'Could not cancel the order.'));
        return;
      }
      emit(OrderCancelSuccessState(data));
    } catch (_) {
      emit(const OrderCancelFailureState(
          'Something went wrong. Please try again.'));
    }
  }
}