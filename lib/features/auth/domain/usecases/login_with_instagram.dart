import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/instagram_user.dart';
import '../repositories/auth_repository.dart';

class LoginWithInstagram implements UseCase<InstagramUser, NoParams> {
  final AuthRepository repository;

  LoginWithInstagram(this.repository);

  @override
  Future<Either<Failure, InstagramUser>> call(NoParams params) {
    return repository.loginWithInstagram();
  }
}
