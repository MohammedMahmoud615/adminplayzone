import 'package:equatable/equatable.dart';

class AnnouncementResult extends Equatable {
  final int recipientCount;
  final int insertedCount;

  const AnnouncementResult({
    required this.recipientCount,
    required this.insertedCount,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [recipientCount,insertedCount];
}