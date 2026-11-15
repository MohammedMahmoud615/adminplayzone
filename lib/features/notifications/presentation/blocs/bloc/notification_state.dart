import 'package:adminplayzone/features/notifications/domain/entities/announcement_result.dart';
import 'package:equatable/equatable.dart';


abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationSuccess extends NotificationState {
  final AnnouncementResult result;

  const NotificationSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}