import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login_with_instagram.dart';
import '../../features/auth/domain/usecases/logout_user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/conversations/data/datasources/conversation_local_data_source.dart';
import '../../features/conversations/data/datasources/conversation_remote_data_source.dart';
import '../../features/conversations/data/repositories/conversation_repository_impl.dart';
import '../../features/conversations/domain/repositories/conversation_repository.dart';
import '../../features/conversations/domain/usecases/get_conversations.dart';
import '../../features/conversations/domain/usecases/get_messages.dart';
import '../../features/conversations/domain/usecases/mark_conversation_read.dart';
import '../../features/conversations/domain/usecases/send_message.dart';
import '../../features/conversations/presentation/bloc/chat/chat_bloc.dart';
import '../../features/conversations/presentation/bloc/conversation_list/conversation_list_bloc.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../network/session_expiry_notifier.dart';
import '../notifications/active_conversation_tracker.dart';
import '../notifications/notification_service.dart';

final sl = GetIt.instance;

/// Wires up every dependency for the app using the classic Clean
/// Architecture layering: data sources -> repositories -> use cases ->
/// blocs. Swapping the mock data sources for real Graph API-backed ones
/// only requires changing the two `registerLazySingleton<...DataSource>`
/// calls below.
Future<void> initDependencyInjection() async {
  // ---- Core ----
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton(() => SessionExpiryNotifier());
  sl.registerLazySingleton(() => NotificationService());
  sl.registerLazySingleton(() => ActiveConversationTracker());

  sl.registerLazySingleton(() => DioClient(
        tokenProvider: () => sl<AuthLocalDataSource>().getAccessToken(),
        onUnauthorized: () async => sl<SessionExpiryNotifier>().notify(),
      ));

  // ---- Auth feature ----
  sl.registerLazySingleton<AuthRemoteDataSource>(
      () => MockAuthRemoteDataSource());
  sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
        networkInfo: sl(),
        sessionExpiryNotifier: sl(),
      ));

  sl.registerLazySingleton(() => LoginWithInstagram(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  sl.registerFactory(() => AuthBloc(
        loginWithInstagram: sl(),
        logoutUser: sl(),
        getCurrentUser: sl(),
        authRepository: sl(),
      ));

  // ---- Conversations feature ----
  sl.registerLazySingleton<ConversationRemoteDataSource>(
    () => MockConversationRemoteDataSource(),
  );
  sl.registerLazySingleton<ConversationLocalDataSource>(
    () => ConversationLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ConversationRepository>(
      () => ConversationRepositoryImpl(
            remoteDataSource: sl(),
            localDataSource: sl(),
            networkInfo: sl(),
          ));

  sl.registerLazySingleton(() => GetConversations(sl()));
  sl.registerLazySingleton(() => GetMessages(sl()));
  sl.registerLazySingleton(() => SendMessage(sl()));
  sl.registerLazySingleton(() => MarkConversationRead(sl()));

  sl.registerFactory(() => ConversationListBloc(
        getConversations: sl(),
        repository: sl(),
      ));
  sl.registerFactory(() => ChatBloc(
        getMessages: sl(),
        sendMessage: sl(),
        markConversationRead: sl(),
        repository: sl(),
      ));
}
