class CountState {
  final int cartCount;

  const CountState({this.cartCount = 0});

  CountState copyWith({int? cartCount}) =>
      CountState(cartCount: cartCount ?? this.cartCount);
}