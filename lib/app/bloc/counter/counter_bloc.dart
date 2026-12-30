// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../apiprovider/counterprovider.dart';
// import '../../core/utils/object_factory.dart';
// import '../../data/models/countermodel.dart';
// import '../../data/models/statemodel.dart';
// import 'counter_event.dart';
// import 'counter_state.dart';
//
// class CountBloc extends Bloc<CountEvent, CountState> {
//   final CountProvider _provider;
//
//   CountBloc({CountProvider? provider})
//       : _provider = provider ?? CountProvider(),
//         super(const CountState()) {
//     on<LoadCartCountEvent>(_onLoadCart);
//     on<ResetCountsEvent>((e, emit) => emit(const CountState()));
//   }
//
//   bool get _hasToken => ObjectFactory().prefs.hasAuthToken;
//
//   Future<void> _onLoadCart(
//       LoadCartCountEvent e, Emitter<CountState> emit) async {
//     // Guest user: no token -> do NOT call the API (it would return 401)
//     if (!_hasToken) {
//       emit(const CountState());
//       return;
//     }
//     final res = await _provider.cartCountProvider();
//     final data = res.payload<CountResponse>();
//     // On failure keep the old number: a badge must never disturb the UI
//     if (data != null) emit(state.copyWith(cartCount: data.count));
//   }
// }
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/counterprovider.dart';
import '../../core/utils/object_factory.dart';
import '../../data/models/countermodel.dart';
import '../../data/models/statemodel.dart';
import 'counter_event.dart';
import 'counter_state.dart';

class CountBloc extends Bloc<CountEvent, CountState> {
  final CountProvider _provider;

  /// Id of the latest count request, so a slow old reply can be ignored.
  int _request = 0;

  CountBloc({CountProvider? provider})
      : _provider = provider ?? CountProvider(),
        super(const CountState()) {
    on<LoadCartCountEvent>(_onLoadCart);
    on<ResetCountsEvent>((e, emit) {
      _request++; // drop any reply still on the way
      emit(const CountState());
    });
  }

  bool get _hasToken => ObjectFactory().prefs.hasAuthToken;

  Future<void> _onLoadCart(
      LoadCartCountEvent e, Emitter<CountState> emit) async {
    // Guest user: no token -> do NOT call the API (it would return 401)
    if (!_hasToken) {
      emit(const CountState());
      return;
    }
    final request = ++_request;
    final res = await _provider.cartCountProvider();
    if (request != _request) return; // a newer request replaced this one
    final data = res.payload<CountResponse>();
    // On failure keep the old number: a badge must never disturb the UI
    if (data != null) emit(state.copyWith(cartCount: data.count));
  }
}