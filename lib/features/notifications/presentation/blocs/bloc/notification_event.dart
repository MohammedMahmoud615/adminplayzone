import 'package:equatable/equatable.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class SendAnnouncementEvent extends NotificationEvent {
  final String title;
  final String body;

  const SendAnnouncementEvent({
    required this.title,
    required this.body,
  });

  @override
  List<Object?> get props => [title, body];
}