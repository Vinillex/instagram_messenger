import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/network/session_expiry_notifier.dart';
import '../../domain/entities/instagram_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  final SessionExpiryNotifier sessionExpiryNotifier;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
    required this.sessionExpiryNotifier,
  });

  @override
  Stream<void> get onSessionExpired => sessionExpiryNotifier.stream;

  @override
  Future<Either<Failure, InstagramUser>> loginWithInstagram() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(
        'You need an internet connection to log in with Instagram.',
      ));
    }
    try {
      final result = await remoteDataSource.loginWithInstagram();
      await localDataSource.cacheSession(
        accessToken: result.accessToken,
        user: result.user,
      );
      return Right(result.user);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, InstagramUser>> getCurrentUser() async {
    try {
      final token = await localDataSource.getAccessToken();
      final user = await localDataSource.getCachedUser();
      if (token == null || user == null) {
        return const Left(AuthenticationFailure('No active session.'));
      }
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<bool> hasStoredSession() async {
    try {
      final token = await localDataSource.getAccessToken();
      return token != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.clearSession();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }
}
