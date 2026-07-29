import 'package:flutter_test/flutter_test.dart';
import 'package:insta_messenger/features/conversations/data/models/message_model.dart';
import 'package:insta_messenger/features/conversations/data/models/shared_media_model.dart';
import 'package:insta_messenger/features/conversations/domain/entities/message.dart';
import 'package:insta_messenger/features/conversations/domain/entities/shared_media.dart';

void main() {
  final sentAt = DateTime.fromMillisecondsSinceEpoch(1700000000000);

  test('MessageModel toMap/fromMap round trip preserves all fields', () {
    final message = MessageModel(
      id: 'msg_1',
      conversationId: 'convo_1',
      senderId: 'convo_1',
      isFromMe: false,
      text: 'hello there',
      sentAt: sentAt,
      status: MessageStatus.delivered,
    );

    final restored = MessageModel.fromMap(message.toMap());

    expect(restored.id, message.id);
    expect(restored.conversationId, message.conversationId);
    expect(restored.isFromMe, message.isFromMe);
    expect(restored.text, message.text);
    expect(restored.sentAt, message.sentAt);
    expect(restored.status, message.status);
  });

  test('MessageModel with shared media round trips through the cache map', () {
    const media = SharedMediaModel(
      mediaId: 'reel_1',
      type: SharedMediaType.reel,
      thumbnailUrl: 'https://example.com/thumb.jpg',
      ownerUsername: 'someone',
      permalink: 'https://instagram.com/reel/xyz/',
      caption: 'caption text',
    );
    final message = MessageModel(
      id: 'msg_2',
      conversationId: 'convo_1',
      senderId: 'me',
      isFromMe: true,
      sharedMedia: media,
      sentAt: sentAt,
      status: MessageStatus.sent,
    );

    final restored = MessageModel.fromMap(message.toMap());

    expect(restored.sharedMedia, isNotNull);
    expect(restored.sharedMedia!.mediaId, media.mediaId);
    expect(restored.sharedMedia!.type, media.type);
    expect(restored.sharedMedia!.permalink, media.permalink);
  });

  test('copyWith only changes the requested fields', () {
    final message = MessageModel(
      id: 'temp_1',
      conversationId: 'convo_1',
      senderId: 'me',
      isFromMe: true,
      text: 'hi',
      sentAt: sentAt,
      status: MessageStatus.sending,
    );

    final failed = message.copyWith(status: MessageStatus.failed);

    expect(failed.status, MessageStatus.failed);
    expect(failed.id, message.id);
    expect(failed.text, message.text);
  });
}
