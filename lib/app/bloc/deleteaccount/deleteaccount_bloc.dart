import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/delete_accountprovider.dart';
import '../../core/utils/object_factory.dart';
import '../../data/models/deleteaccountmodel.dart';
import '../../data/models/statemodel.dart';
import 'deleteaccount_event.dart';
import 'deleteaccount_state.dart';

class DeleteAccountBloc
    extends Bloc<DeleteAccountEvent, DeleteAccountState> {
  final DeleteAccountProvider _provider;

  DeleteAccountBloc({DeleteAccountProvider? provider})
      : _provider = provider ?? DeleteAccountProvider(),
        super(const DeleteAccountInitialState()) {
    on<DeleteAccountRequestedEvent>(_onDelete);
  }

  Future<void> _onDelete(DeleteAccountRequestedEvent e,
      Emitter<DeleteAccountState> emit) async {
    if (state is DeleteAccountLoadingState) return; // block double tap
    emit(const DeleteAccountLoadingState());

    final res = await _provider.deleteAccountProvider(e.request);
    final data = res.payload<DeleteAccountResponse>();

    if (data == null) {
      emit(DeleteAccountFailureState(
          errorMessage: res.errorText() ?? 'Could not delete the account.'));
      return;
    }

    // account is gone on the server -> wipe the local session
    await ObjectFactory().prefs.clearSession();

    emit(DeleteAccountSuccessState(
      message: data.message.isNotEmpty
          ? data.message
          : 'Account deleted successfully.',
    ));
  }
}