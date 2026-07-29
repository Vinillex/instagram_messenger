import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_local_data_source.dart';
import '../datasources/conversation_remote_data_source.dart';
import '../models/message_model.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationRemoteDataSource remoteDataSource;
  final ConversationLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  final _incomingController = StreamController<Message>.broadcast();
  StreamSubscription<MessageModel>? _remoteSubscription;

  ConversationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  }) {
    // Every incoming message is written to the cache before it's re-emitted,
    // so any bloc that subscribes late still ends up consistent with what's
    // on disk.
    _remoteSubscription =
        remoteDataSource.incomingMessages.listen((message) async {
      try {
        await localDataSource.upsertMessage(message, incrementUnread: true);
      } on CacheException {
        // Cache write failed; still forward the message so the UI updates,
        // it just won't survive an app restart until the next full sync.
      }
      _incomingController.add(message);
    });
  }

  @override
  Stream<Message> watchIncomingMessages() => _incomingController.stream;

  @override
  Future<Either<Failure, List<Conversation>>> getConversations({
    bool forceRefresh = false,
  }) async {
    final isOnline = await networkInfo.isConnected;

    if (!isOnline) {
      return _cachedConversationsOrFailure();
    }

    try {
      final remote = await remoteDataSource.getConversations();
      await localDataSource.cacheConversations(remote);
      return Right(remote);
    } on ServerException catch (e) {
      return _cachedConversationsOrFailure(fallbackMessage: e.message);
    } on NetworkException catch (e) {
      return _cachedConversationsOrFailure(fallbackMessage: e.message);
    } on AuthenticationException catch (e) {
      return Left(AuthenticationFailure(e.message));
    } catch (_) {
      return _cachedConversationsOrFailure();
    }
  }

  Future<Either<Failure, List<Conversation>>> _cachedConversationsOrFailure({
    String? fallbackMessage,
  }) async {
    try {
      final cached = await localDataSource.getCachedConversations();
      if (cached.isEmpty) {
        return Left(NetworkFailure(
          fallbackMessage ?? 'No internet connection and nothing cached yet.',
        ));
      }
      return Right(cached);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getMessages(
    String conversationId, {
    bool forceRefresh = false,
  }) async {
    final isOnline = await networkInfo.isConnected;

    if (!isOnline) {
      return _cachedMessagesOrFailure(conversationId);
    }

    try {
      final remote = await remoteDataSource.getMessages(conversationId);
      await localDataSource.cacheMessages(conversationId, remote);
      return Right(remote);
    } on ConversationNotFoundException catch (e) {
      return Left(ConversationNotFoundFailure(e.message));
    } on ServerException catch (e) {
      return _cachedMessagesOrFailure(conversationId,
          fallbackMessage: e.message);
    } on NetworkException catch (e) {
      return _cachedMessagesOrFailure(conversationId,
          fallbackMessage: e.message);
    } catch (_) {
      return _cachedMessagesOrFailure(conversationId);
    }
  }

  Future<Either<Failure, List<Message>>> _cachedMessagesOrFailure(
    String conversationId, {
    String? fallbackMessage,
  }) async {
    try {
      final cached = await localDataSource.getCachedMessages(conversationId);
      if (cached.isEmpty) {
        return Left(NetworkFailure(
          fallbackMessage ?? 'No internet connection and nothing cached yet.',
        ));
      }
      return Right(cached);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Message>> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(
        'No internet connection. Your message will not be sent.',
      ));
    }
    try {
      final sent = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        text: text,
      );
      await localDataSource.upsertMessage(sent, incrementUnread: false);
      return Right(sent);
    } on ConversationNotFoundException catch (e) {
      return Left(ConversationNotFoundFailure(e.message));
    } on MessageSendException catch (e) {
      return Left(MessageSendFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (_) {
      return const Left(MessageSendFailure());
    }
  }

  @override
  Future<Either<Failure, void>> markConversationRead(
      String conversationId) async {
    try {
      await localDataSource.markConversationRead(conversationId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  void dispose() {
    _remoteSubscription?.cancel();
    _incomingController.close();
    remoteDataSource.dispose();
  }
}
