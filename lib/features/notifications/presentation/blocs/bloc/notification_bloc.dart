
import 'package:adminplayzone/features/notifications/domain/send_announcement_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc
    extends Bloc<NotificationEvent, NotificationState> {
  final SendAnnouncementUseCase sendAnnouncementUseCase;

  NotificationBloc({
    required this.sendAnnouncementUseCase,
  }) : super(const NotificationInitial()) {
    on<SendAnnouncementEvent>(_onSendAnnouncement);
  }

  Future<void> _onSendAnnouncement(
    SendAnnouncementEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationLoading());

    final result = await sendAnnouncementUseCase(
      title: event.title,
      body: event.body,
    );

    result.fold(
      (failure) {
        emit(const NotificationError(
          'حدث خطأ أثناء إرسال الإشعار',
        ));
      },
      (announcementResult) {
        emit(NotificationSuccess(announcementResult));
      },
    );
  }
}
