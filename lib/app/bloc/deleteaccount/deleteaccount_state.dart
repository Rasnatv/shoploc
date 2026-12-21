abstract class DeleteAccountState {
  const DeleteAccountState();
}

class DeleteAccountInitialState extends DeleteAccountState {
  const DeleteAccountInitialState();
}

class DeleteAccountLoadingState extends DeleteAccountState {
  const DeleteAccountLoadingState();
}

class DeleteAccountSuccessState extends DeleteAccountState {
  final String message;
  const DeleteAccountSuccessState({required this.message});
}

class DeleteAccountFailureState extends DeleteAccountState {
  final String errorMessage;
  const DeleteAccountFailureState({required this.errorMessage});
}