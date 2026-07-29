import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/shared_media.dart';
import '../../../media_viewer/presentation/pages/media_viewer_page.dart';

/// Renders a shared reel/post inside a message bubble. Tapping it is the
/// *only* way to see that piece of content — there is no feed, no
/// discover tab, and no way to reach the sender's other posts from here.
class SharedMediaBubble extends StatelessWidget {
  final SharedMedia media;

  const SharedMediaBubble({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final isReel = media.type == SharedMediaType.reel;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => MediaViewerPage(media: media)),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            AspectRatio(
              aspectRatio: isReel ? 9 / 12 : 1,
              child: CachedNetworkImage(
                imageUrl: media.thumbnailUrl,
                fit: BoxFit.cover,
                width: 220,
                placeholder: (_, __) => const ColoredBox(color: Colors.black12),
                errorWidget: (_, __, ___) => const ColoredBox(
                  color: Colors.black12,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isReel
                        ? Icons.movie_creation_outlined
                        : Icons.grid_view_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isReel ? 'Reel' : 'Post',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
