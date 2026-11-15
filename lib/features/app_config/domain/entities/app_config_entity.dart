import 'package:equatable/equatable.dart';

class AppConfigEntity extends Equatable {
  final bool isEnabled;
  final String message;
  final String minimumVersion;
  final String latestVersion;

  const AppConfigEntity({
    required this.isEnabled,
    required this.message,
    required this.minimumVersion,
    required this.latestVersion,
  });

  @override
  List<Object?> get props => [
        isEnabled,
        message,
        minimumVersion,
        latestVersion,
      ];
}