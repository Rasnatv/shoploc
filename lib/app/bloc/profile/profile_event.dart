import '../../data/models/profilemodel.dart';

abstract class ProfileEvent {
  const ProfileEvent();
}

class UpdateProfileEvent extends ProfileEvent {
  final UpdateProfileRequest request;
  const UpdateProfileEvent({required this.request});
}