abstract class ProfileState {
  const ProfileState();
}

class ProfileInitialState extends ProfileState {
  const ProfileInitialState();
}

class ProfileUpdatingState extends ProfileState {
  const ProfileUpdatingState();
}

class ProfileUpdatedState extends ProfileState {
  final String message;
  final String name;
  const ProfileUpdatedState({required this.message, required this.name});
}

class ProfileErrorState extends ProfileState {
  final String errorMessage;
  const ProfileErrorState({required this.errorMessage});
}