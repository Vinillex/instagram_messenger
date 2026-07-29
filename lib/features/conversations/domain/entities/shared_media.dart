import 'package:equatable/equatable.dart';

enum SharedMediaType { post, reel }

/// A post or reel someone shared inside a DM. This is the *only* piece of
/// another account's content this app ever surfaces, and only once the
/// user explicitly taps the shared bubble — there is no browsing/discovery
/// surface for media in general.
class SharedMedia extends Equatable {
  final String mediaId;
  final SharedMediaType type;
  final String thumbnailUrl;
  final String? caption;
  final String ownerUsername;
  final String permalink;

  const SharedMedia({
    required this.mediaId,
    required this.type,
    required this.thumbnailUrl,
    required this.ownerUsername,
    required this.permalink,
    this.caption,
  });

  @override
  List<Object?> get props =>
      [mediaId, type, thumbnailUrl, caption, ownerUsername, permalink];
}
