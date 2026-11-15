import 'package:adminplayzone/core/error/failuer.dart';
import 'package:dartz/dartz.dart';
import '../entities/announcement_result.dart';

abstract class NotificationRepository {
  Future<Either<Failuer, AnnouncementResult>> sendAnnouncement({
    required String title,
    required String body,
  });
}