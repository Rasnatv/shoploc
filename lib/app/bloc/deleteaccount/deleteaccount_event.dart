import '../../data/models/deleteaccountmodel.dart';

abstract class DeleteAccountEvent {
  const DeleteAccountEvent();
}

class DeleteAccountRequestedEvent extends DeleteAccountEvent {
  final DeleteAccountRequest request;
  const DeleteAccountRequestedEvent({required this.request});
}