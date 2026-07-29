import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../../core/error/exceptions.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

/// SQLite-backed cache that makes the inbox usable offline: conversations
/// and messages are written here on every successful sync so the app has
/// something real to show even with no connectivity, and so it isn't
/// dependent on the Instagram app being installed at all.
abstract class ConversationLocalDataSource {
  Future<List<ConversationModel>> getCachedConversations();

  Future<void> cacheConversations(List<ConversationModel> conversations);

  Future<List<MessageModel>> getCachedMessages(String conversationId);

  Future<void> cacheMessages(
      String conversationId, List<MessageModel> messages);

  /// Upserts a single message and bumps its conversation's last-message /
  /// unread-count / updated-at fields accordingly.
  Future<void> upsertMessage(MessageModel message,
      {required bool incrementUnread});

  Future<void> markConversationRead(String conversationId);

  Future<void> clearAll();
}

class ConversationLocalDataSourceImpl implements ConversationLocalDataSource {
  static const _dbName = 'insta_messenger_cache.db';
  static const _conversationsTable = 'conversations';
  static const _messagesTable = 'messages';

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, _dbName),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_conversationsTable (
            id TEXT PRIMARY KEY,
            participant_username TEXT NOT NULL,
            participant_full_name TEXT NOT NULL,
            participant_avatar_url TEXT,
            unread_count INTEGER NOT NULL DEFAULT 0,
            updated_at INTEGER NOT NULL,
            last_message_id TEXT,
            last_message_sender_id TEXT,
            last_message_is_from_me INTEGER,
            last_message_text TEXT,
            last_message_shared_media_json TEXT,
            last_message_sent_at INTEGER,
            last_message_status TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE $_messagesTable (
            id TEXT PRIMARY KEY,
            conversation_id TEXT NOT NULL,
            sender_id TEXT NOT NULL,
            is_from_me INTEGER NOT NULL,
            text TEXT,
            shared_media_json TEXT,
            sent_at INTEGER NOT NULL,
            status TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_messages_conversation ON $_messagesTable(conversation_id, sent_at)',
        );
      },
    );
    return _db!;
  }

  @override
  Future<List<ConversationModel>> getCachedConversations() async {
    try {
      final db = await _database;
      final rows =
          await db.query(_conversationsTable, orderBy: 'updated_at DESC');
      return rows.map(ConversationModel.fromMap).toList();
    } catch (_) {
      throw const CacheException('Could not load cached conversations.');
    }
  }

  @override
  Future<void> cacheConversations(List<ConversationModel> conversations) async {
    try {
      final db = await _database;
      final batch = db.batch();
      for (final c in conversations) {
        batch.insert(
          _conversationsTable,
          c.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    } catch (_) {
      throw const CacheException('Could not save conversations locally.');
    }
  }

  @override
  Future<List<MessageModel>> getCachedMessages(String conversationId) async {
    try {
      final db = await _database;
      final rows = await db.query(
        _messagesTable,
        where: 'conversation_id = ?',
        whereArgs: [conversationId],
        orderBy: 'sent_at ASC',
      );
      return rows.map(MessageModel.fromMap).toList();
    } catch (_) {
      throw const CacheException('Could not load cached messages.');
    }
  }

  @override
  Future<void> cacheMessages(
      String conversationId, List<MessageModel> messages) async {
    try {
      final db = await _database;
      final batch = db.batch();
      for (final m in messages) {
        batch.insert(
          _messagesTable,
          m.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    } catch (_) {
      throw const CacheException('Could not save messages locally.');
    }
  }

  @override
  Future<void> upsertMessage(
    MessageModel message, {
    required bool incrementUnread,
  }) async {
    try {
      final db = await _database;
      await db.insert(
        _messagesTable,
        message.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final existing = await db.query(
        _conversationsTable,
        where: 'id = ?',
        whereArgs: [message.conversationId],
      );
      if (existing.isEmpty) return;

      final current = ConversationModel.fromMap(existing.first);
      final updated = current.copyWith(
        lastMessage: message,
        updatedAt: message.sentAt,
        unreadCount:
            incrementUnread ? current.unreadCount + 1 : current.unreadCount,
      );
      await db.update(
        _conversationsTable,
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [message.conversationId],
      );
    } catch (_) {
      throw const CacheException('Could not save the new message locally.');
    }
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    try {
      final db = await _database;
      await db.update(
        _conversationsTable,
        {'unread_count': 0},
        where: 'id = ?',
        whereArgs: [conversationId],
      );
    } catch (_) {
      throw const CacheException('Could not update read status locally.');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final db = await _database;
      await db.delete(_conversationsTable);
      await db.delete(_messagesTable);
    } catch (_) {
      throw const CacheException('Could not clear local cache.');
    }
  }
}
