import 'package:adminplayzone/core/error/failuer.dart';
import 'package:adminplayzone/features/notifications/domain/entities/announcement_result.dart';
import 'package:adminplayzone/features/notifications/domain/repositories/notification_repository.dart';
import 'package:dartz/dartz.dart';


class SendAnnouncementUseCase {
  final NotificationRepository repository;

  SendAnnouncementUseCase(this.repository);

  Future<Either<Failuer, AnnouncementResult>> call({
    required String title,
    required String body,
  }) {
    return repository.sendAnnouncement(
      title: title,
      body: body,
    );
  }
}