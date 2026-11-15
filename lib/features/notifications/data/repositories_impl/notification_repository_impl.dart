import 'package:adminplayzone/core/error/failuer.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/announcement_result.dart';
import '../../domain/repositories/notification_repository.dart';
import '../data_sources/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failuer, AnnouncementResult>> sendAnnouncement({
    required String title,
    required String body,
  }) async {
    try {
      final response = await remoteDataSource.sendAnnouncement(
        title: title,
        body: body,
      );

      final result = AnnouncementResult(
        recipientCount: response['recipient_count'] as int,
        insertedCount: response['inserted_count'] as int,
      );

      return Right(result);
    } catch (e) {
      
      return Left(ServerFailure(e.toString()));
    }
  }
}