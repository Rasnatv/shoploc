abstract class CountEvent {
  const CountEvent();
}

/// Loads the cart count.
class LoadCartCountEvent extends CountEvent {
  const LoadCartCountEvent();
}

/// Local reset (logout / session expired). Does NOT call the API.
class ResetCountsEvent extends CountEvent {
  const ResetCountsEvent();
}