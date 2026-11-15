import 'package:equatable/equatable.dart';

abstract class Failuer extends Equatable {

  final String message;

  const Failuer(this.message);

  @override
  List<Object?> get props => [message];
}


class ServerFailure extends Failuer {
  const ServerFailure(super.message);
}



class NoInternetFailure extends Failuer {
const  NoInternetFailure(super.message);
}