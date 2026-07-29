import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insta_messenger/core/error/failures.dart';
import 'package:insta_messenger/core/network/session_expiry_notifier.dart';
import 'package:insta_messenger/features/auth/domain/entities/instagram_user.dart';
import 'package:insta_messenger/features/auth/domain/repositories/auth_repository.dart';
import 'package:insta_messenger/features/auth/domain/usecases/get_current_user.dart';
import 'package:insta_messenger/features/auth/domain/usecases/login_with_instagram.dart';
import 'package:insta_messenger/features/auth/domain/usecases/logout_user.dart';
import 'package:insta_messenger/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late LoginWithInstagram loginWithInstagram;
  late LogoutUser logoutUser;
  late GetCurrentUser getCurrentUser;
  late SessionExpiryNotifier sessionExpiryNotifier;

  const user = InstagramUser(
    id: 'me_1',
    username: 'vinit.codes',
    fullName: 'Vinit Shettigar',
    accountType: AccountType.creator,
  );

  setUp(() {
    repository = MockAuthRepository();
    loginWithInstagram = LoginWithInstagram(repository);
    logoutUser = LogoutUser(repository);
    getCurrentUser = GetCurrentUser(repository);
    sessionExpiryNotifier = SessionExpiryNotifier();
    when(() => repository.onSessionExpired)
        .thenAnswer((_) => sessionExpiryNotifier.stream);
  });

  AuthBloc buildBloc() => AuthBloc(
        loginWithInstagram: loginWithInstagram,
        logoutUser: logoutUser,
        getCurrentUser: getCurrentUser,
        authRepository: repository,
      );

  group('AuthCheckRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Authenticated] when a valid session exists',
      setUp: () {
        when(() => repository.hasStoredSession()).thenAnswer((_) async => true);
        when(() => repository.getCurrentUser())
            .thenAnswer((_) async => const Right(user));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [const AuthLoading(), const AuthAuthenticated(user)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Unauthenticated] when there is no stored session',
      setUp: () {
        when(() => repository.hasStoredSession())
            .thenAnswer((_) async => false);
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthCheckRequested()),
      expect: () => [const AuthLoading(), const AuthUnauthenticated()],
    );
  });

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Authenticated] on successful login',
      setUp: () {
        when(() => repository.loginWithInstagram())
            .thenAnswer((_) async => const Right(user));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthLoginRequested()),
      expect: () => [const AuthLoading(), const AuthAuthenticated(user)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Loading, Failure] when Instagram denies login',
      setUp: () {
        when(() => repository.loginWithInstagram()).thenAnswer(
            (_) async => const Left(AuthenticationFailure('denied')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthLoginRequested()),
      expect: () => [const AuthLoading(), const AuthFailure('denied')],
    );
  });

  blocTest<AuthBloc, AuthState>(
    'session expiry stream forces logout back to Unauthenticated',
    setUp: () {
      when(() => repository.logout())
          .thenAnswer((_) async => const Right(null));
    },
    build: buildBloc,
    act: (bloc) => sessionExpiryNotifier.notify(),
    wait: const Duration(milliseconds: 10),
    expect: () => [isA<AuthUnauthenticated>()],
  );
}
