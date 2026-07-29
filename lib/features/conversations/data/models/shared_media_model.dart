import '../../domain/entities/shared_media.dart';

class SharedMediaModel extends SharedMedia {
  const SharedMediaModel({
    required super.mediaId,
    required super.type,
    required super.thumbnailUrl,
    required super.ownerUsername,
    required super.permalink,
    super.caption,
  });

  factory SharedMediaModel.fromJson(Map<String, dynamic> json) {
    return SharedMediaModel(
      mediaId: json['media_id'] as String,
      type: SharedMediaType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SharedMediaType.post,
      ),
      thumbnailUrl: json['thumbnail_url'] as String,
      ownerUsername: json['owner_username'] as String,
      permalink: json['permalink'] as String,
      caption: json['caption'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'media_id': mediaId,
        'type': type.name,
        'thumbnail_url': thumbnailUrl,
        'owner_username': ownerUsername,
        'permalink': permalink,
        'caption': caption,
      };

  factory SharedMediaModel.fromEntity(SharedMedia media) {
    if (media is SharedMediaModel) return media;
    return SharedMediaModel(
      mediaId: media.mediaId,
      type: media.type,
      thumbnailUrl: media.thumbnailUrl,
      ownerUsername: media.ownerUsername,
      permalink: media.permalink,
      caption: media.caption,
    );
  }
}
