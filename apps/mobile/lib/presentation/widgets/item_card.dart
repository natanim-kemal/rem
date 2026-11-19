import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';

class ItemCard extends StatelessWidget {
  final String title;
  final String url;
  final String priority;
  final String type;
  final String? thumbnailUrl;
  final String? readTime;
  final String? date;
  final VoidCallback? onTap;

  const ItemCard({
    super.key,
    required this.title,
    required this.url,
    required this.priority,
    required this.type,
    this.thumbnailUrl,
    this.readTime,
    this.date,
    this.onTap,
  });

  bool _isLocalFile(String path) {
    return path.startsWith('/') || path.startsWith('file://');
  }

  IconData _getTypeIcon() {
    switch (type) {
      case 'image':
        return CupertinoIcons.photo;
      case 'video':
        return CupertinoIcons.play_circle;
      case 'book':
        return CupertinoIcons.book;
      case 'note':
        return CupertinoIcons.doc_text;
      default:
        return CupertinoIcons.link;
    }
  }

  String _sourceLabel() {
    if (_isXSource(url)) return 'X';
    final trimmed = url.trim();
    if (trimmed.isEmpty || trimmed == 'No URL') return 'Saved item';
    var uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) {
      uri = Uri.tryParse('https://$trimmed');
    }
    var host = uri?.host.toLowerCase() ?? '';
    if (host.startsWith('www.')) host = host.substring(4);
    return host.isEmpty ? 'Saved item' : host;
  }

  bool _isXSource(String sourceUrl) {
    final trimmed = sourceUrl.trim();
    if (trimmed.isEmpty) return false;
    var uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) {
      uri = Uri.tryParse('https://$trimmed');
    }
    final host = uri?.host.toLowerCase() ?? '';
    return host == 'x.com' ||
        host.endsWith('.x.com') ||
        host == 'twitter.com' ||
        host.endsWith('.twitter.com') ||
        host == 'mobile.twitter.com' ||
        host == 't.co';
  }

  @override
  Widget build(BuildContext context) {
    final isHigh = priority.toLowerCase() == 'high';
    final metadata = <String>[_sourceLabel()];
    if (date != null && date!.isNotEmpty) metadata.add(date!);
    if (readTime != null && readTime!.isNotEmpty) metadata.add(readTime!);

    final hasThumbnail = thumbnailUrl != null && thumbnailUrl!.isNotEmpty;
    final isLocalThumbnail = hasThumbnail && _isLocalFile(thumbnailUrl!);
    final cacheSize = (56 * MediaQuery.of(context).devicePixelRatio).round();

    Widget neutralThumb() => Container(
          width: 56,
          height: 56,
          color: context.surfaceElevated,
          child: Icon(
            CupertinoIcons.photo,
            size: 20,
            color: context.textTertiary,
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.divider, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _getTypeIcon(),
                  size: 20,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isHigh
                                ? context.accentText
                                : context.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(height: 1.25),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      metadata.join('  ·  '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (hasThumbnail) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: isLocalThumbnail
                      ? Image.file(
                          File(thumbnailUrl!),
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          cacheWidth: cacheSize,
                          cacheHeight: cacheSize,
                          errorBuilder: (_, __, ___) => neutralThumb(),
                        )
                      : CachedNetworkImage(
                          imageUrl: thumbnailUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          memCacheWidth: cacheSize,
                          memCacheHeight: cacheSize,
                          placeholder: (_, __) => neutralThumb(),
                          errorWidget: (_, __, ___) => neutralThumb(),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
