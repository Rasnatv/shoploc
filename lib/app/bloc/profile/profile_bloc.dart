import 'package:flutter_bloc/flutter_bloc.dart';
import '../../apiprovider/profileprovider.dart';
import '../../core/utils/object_factory.dart';
import '../../data/models/profilemodel.dart';
import '../../data/models/statemodel.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileProvider _provider;

  ProfileBloc({ProfileProvider? provider})
      : _provider = provider ?? ProfileProvider(),
        super(const ProfileInitialState()) {
    on<UpdateProfileEvent>(_onUpdate);
  }

  Future<void> _onUpdate(
      UpdateProfileEvent e, Emitter<ProfileState> emit) async {
    if (state is ProfileUpdatingState) return;
    emit(const ProfileUpdatingState());

    final res = await _provider.updateProfileProvider(e.request);
    final data = res.payload<UpdateProfileResponse>();

    if (data == null) {
      emit(ProfileErrorState(
          errorMessage: res.errorText() ?? 'Could not update profile.'));
      return;
    }

    // keep the saved name in sync so the Account screen shows it
    final newName = data.name.isNotEmpty ? data.name : e.request.name;
    ObjectFactory().prefs.setUserName(newName);
    if (data.email.isNotEmpty) ObjectFactory().prefs.setUserEmail(data.email);

    emit(ProfileUpdatedState(
      message: data.message.isNotEmpty
          ? data.message
          : 'Profile updated successfully.',
      name: newName,
    ));
  }
}