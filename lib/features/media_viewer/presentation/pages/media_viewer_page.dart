import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../conversations/domain/entities/shared_media.dart';

/// Shows exactly the one post/reel that was shared in a DM. There is no
/// way to reach this screen except by tapping that specific bubble, and
/// there is no link from here to the sender's profile or other content —
/// only an optional handoff to Instagram itself for the full experience.
class MediaViewerPage extends StatelessWidget {
  final SharedMedia media;

  const MediaViewerPage({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    final isReel = media.type == SharedMediaType.reel;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(isReel ? 'Reel' : 'Post'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: isReel ? 9 / 16 : 1,
                  child: CachedNetworkImage(
                    imageUrl: media.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (_, __, ___) => const Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: Colors.white54),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '@${media.ownerUsername}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (media.caption != null) ...[
                    const SizedBox(height: 6),
                    Text(media.caption!,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openInInstagram(context),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open in Instagram'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openInInstagram(BuildContext context) async {
    final uri = Uri.parse(media.permalink);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link.')),
      );
    }
  }
}
