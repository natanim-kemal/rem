import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:rem/providers/data_providers.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'web_view_screen.dart';
import 'chat_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/confirmation_snackbar.dart';
import '../../models/content_block.dart';
import '../../core/services/metadata_service.dart';

class ItemDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  bool _isDeleting = false;

  late String _priority;
  late String _status;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _priority = widget.item['priority'] as String? ?? 'medium';
    _status = widget.item['status'] as String? ?? 'unread';
    final tagsData = widget.item['tags'];
    List<String> parsedTags = [];
    if (tagsData is List) {
      parsedTags = tagsData
          .whereType<String>()
          .where((t) => t.isNotEmpty)
          .toList();
    } else if (tagsData is String) {
      if (tagsData.isNotEmpty && tagsData != '[]') {
        parsedTags = [tagsData];
      }
    }
    _tags = parsedTags
        .where(
          (tag) => tag.isNotEmpty && tag != '[]' && tag != '[' && tag != ']',
        )
        .toList();
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'read':
        return CupertinoIcons.checkmark_circle_fill;
      case 'in_progress':
        return CupertinoIcons.time;
      case 'unread':
      default:
        return CupertinoIcons.circle;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'read':
        return 'Read';
      case 'in_progress':
        return 'In Progress';
      case 'unread':
      default:
        return 'Unread';
    }
  }

  Widget _buildTagChips() {
    if (_tags.isEmpty) {
      return Text(
        'Add tags...',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: context.textTertiary),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _tags.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: context.surfaceElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: context.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.tag, size: 14, color: context.textSecondary),
              const SizedBox(width: 6),
              Text(
                tag,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: context.textSecondary),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _launchUrl(BuildContext context) async {
    final url = Uri.parse(widget.item['url'] ?? '');
    final canLaunch = await canLaunchUrl(url);
    if (!context.mounted) return;

    if (canLaunch) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      showWarningSnackBar(context, 'Could not launch URL');
    }
  }

  Future<void> _deleteItem() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Column(
          children: [
            const Text('Delete Item'),
            const SizedBox(height: 8),
            Divider(color: CupertinoColors.separator.resolveFrom(context)),
          ],
        ),
        content: const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Are you sure you want to delete this item? This action cannot be undone.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      final syncEngine = ref.read(syncEngineProvider);
      final itemId = widget.item['id'] as String?;

      if (itemId != null) {
        await syncEngine.deleteItem(itemId);
      }

      if (mounted) {
        Navigator.pop(context);
        showConfirmationSnackBar(context, 'Item deleted');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        showWarningSnackBar(context, 'Failed to delete item: $e');
      }
    }
  }

  Future<void> _toggleArchive() async {
    final itemId = widget.item['id'] as String?;
    if (itemId == null) return;

    final newStatus = _status == 'archived' ? 'unread' : 'archived';

    try {
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.updateItemStatus(itemId, newStatus);

      if (mounted) {
        setState(() {
          _status = newStatus;
        });
        showConfirmationSnackBar(
          context,
          newStatus == 'archived' ? 'Archived item' : 'Restored item',
        );
      }
    } catch (e) {
      if (mounted) {
        showWarningSnackBar(context, 'Failed to update archive: $e');
      }
    }
  }

  Future<void> _shareItem() async {
    final url = widget.item['url'] as String?;
    final title = widget.item['title'] as String? ?? 'Check this out';

    if (url == null || url.isEmpty) {
      if (mounted) {
        showWarningSnackBar(context, 'No URL to share');
      }
      return;
    }

    try {
      final shareText = '$title\n$url';
      await SharePlus.instance.share(
        ShareParams(text: shareText, subject: title),
      );
    } catch (e) {
      if (mounted) {
        showWarningSnackBar(context, 'Failed to share: $e');
      }
    }
  }

  bool _isXUrl(String url) {
    return url.contains('x.com') || url.contains('twitter.com');
  }

  String? _extractXPostText(String? html) {
    if (html == null || html.isEmpty) return null;
    final match = RegExp(r'<p[^>]*>([\s\S]*?)</p>').firstMatch(html);
    if (match == null) return null;
    final raw = match.group(1) ?? '';
    final noTags = raw.replaceAll(RegExp(r'<[^>]+>'), ' ');
    return noTags.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _loadXContent(String url) async {
    try {
      final metadataService = MetadataService();
      final xEmbed = await metadataService.fetchXOEmbed(url);

      if (!mounted) return;

      if (xEmbed?.html != null) {
        final extractedText = _extractXPostText(xEmbed!.html);
        if (extractedText != null && extractedText.isNotEmpty) {
          final content = [
            ContentBlock(
              type: ContentBlockType.paragraph,
              content: extractedText,
            ),
          ];
          _updateReadTimeFromContent(content);
        }
      }
    } catch (_) {
      // Background logic, ignore errors
    }
  }

  Future<void> _loadContent() async {
    final url = widget.item['url'] as String?;
    if (url == null || url.isEmpty) {
      return;
    }

    if (_isXUrl(url)) {
      await _loadXContent(url);
      return;
    }

    bool isTimedOut = false;

    try {
      final dio = Dio();

      final response = await Future.any([
        dio.get(
          url,
          options: Options(
            responseType: ResponseType.plain,
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
              'Accept':
                  'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
              'Accept-Language': 'en-US,en;q=0.9',
              'Accept-Encoding': 'gzip, deflate',
              'Cache-Control': 'no-cache',
              'Connection': 'keep-alive',
              'Pragma': 'no-cache',
              'Upgrade-Insecure-Requests': '1',
            },
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
          ),
        ),
        Future.delayed(const Duration(seconds: 20), () {
          isTimedOut = true;
          throw Exception('Timeout');
        }),
      ]);

      if (isTimedOut) {
        return;
      }

      if (response.statusCode == 200 && response.data != null) {
        final html = response.data as String;

        final fallbackContent = _extractTextFromHtmlFallback(html);

        List<ContentBlock> content;
        if (fallbackContent.isNotEmpty) {
          content = [
            ContentBlock(
              type: ContentBlockType.paragraph,
              content: fallbackContent,
            ),
          ];
        } else if (widget.item['content'] != null &&
            (widget.item['content'] as String).isNotEmpty) {
          content = [
            ContentBlock(
              type: ContentBlockType.paragraph,
              content: widget.item['content'] as String,
            ),
          ];
        } else {
          return;
        }

        if (mounted) {
          _updateReadTimeFromContent(content);
        }
      } else {
        throw Exception('Failed to fetch content: ${response.statusCode}');
      }
    } on DioException catch (_) {
      // Background logic, ignore errors
    } catch (_) {
      // Background logic, ignore errors
    }
  }

  Future<void> _updateReadTimeFromContent(List<ContentBlock> content) async {
    if (content.isEmpty) return;

    final isExtractionFailed =
        content.length == 1 &&
        content.first.content ==
            'Unable to extract content from this page. Please open the original link.';
    if (isExtractionFailed) return;

    final textContent = content
        .where((block) => block.type == ContentBlockType.paragraph)
        .map((block) => block.content)
        .join(' ');

    if (textContent.trim().isEmpty) return;

    final wordCount = textContent.split(RegExp(r'\s+')).length;
    final readTime = (wordCount / 225).ceil();

    final currentReadTime = widget.item['estimatedReadTime'] as int?;
    if (currentReadTime != readTime) {
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.updateItemReadTime(
        widget.item['id'] as String,
        readTime,
      );
    }
  }

  String _extractTextFromHtmlFallback(String html) {
    String text = html.replaceAll(
      RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<header[^>]*>[\s\S]*?</header>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<footer[^>]*>[\s\S]*?</footer>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<nav[^>]*>[\s\S]*?</nav>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<aside[^>]*>[\s\S]*?</aside>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'<iframe[^>]*>[\s\S]*?</iframe>', caseSensitive: false),
      '',
    );
    text = text.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

    text = text.replaceAll(
      RegExp(r'<(p|div|h[1-6])[^>]*>', caseSensitive: false),
      '\n\n',
    );
    text = text.replaceAll(RegExp(r'<br[^>]*>', caseSensitive: false), '\n');
    text = text.replaceAll(
      RegExp(r'</(p|div|h[1-6]|li|tr)[^>]*>', caseSensitive: false),
      '\n',
    );
    text = text.replaceAll(RegExp(r'</li[^>]*>', caseSensitive: false), '\n');
    text = text.replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ');

    text = text.replaceAll(RegExp(r'<[^>]+>'), '');

    text = text.replaceAll('&nbsp;', ' ');
    text = text.replaceAll('&amp;', '&');
    text = text.replaceAll('&lt;', '<');
    text = text.replaceAll('&gt;', '>');
    text = text.replaceAll('&quot;', '"');
    text = text.replaceAll('&#39;', "'");
    text = text.replaceAll('&apos;', "'");
    text = text.replaceAll('&mdash;', '—');
    text = text.replaceAll('&ndash;', '–');
    text = text.replaceAll('&hellip;', '...');

    text = text.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      if (code != null) {
        return String.fromCharCode(code);
      }
      return match.group(0) ?? '';
    });

    text = text.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '', radix: 16);
      if (code != null) {
        return String.fromCharCode(code);
      }
      return match.group(0) ?? '';
    });

    text = text.replaceAll(RegExp(r'\n\s*\n\s*\n+'), '\n\n');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');
    text = text.replaceAll(RegExp(r'•\s*\n'), '\n');
    text = text.replaceAll(RegExp(r'\n\s*•\s*\n'), '\n');
    text = text.replaceAll(RegExp(r'^\s*•\s*\n', multiLine: true), '');
    text = text.replaceAll(RegExp(r'^\s*•\s*$', multiLine: true), '');
    return text.trim();
  }

  void _showEditPrioritySheet() {
    final theme = Theme.of(context);
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Change Priority', style: TextStyle(fontSize: 15)),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => _updatePriority('high'),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1A8A6E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'High',
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  if (_priority == 'high') ...[
                    const SizedBox(width: 8),
                    Icon(
                      CupertinoIcons.checkmark,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () => _updatePriority('medium'),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2FBF9A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Medium',
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  if (_priority == 'medium') ...[
                    const SizedBox(width: 8),
                    Icon(
                      CupertinoIcons.checkmark,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () => _updatePriority('low'),
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7DDBC4),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Low',
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  if (_priority == 'low') ...[
                    const SizedBox(width: 8),
                    Icon(
                      CupertinoIcons.checkmark,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(fontSize: 15)),
        ),
      ),
    );
  }

  Future<void> _updatePriority(String priority) async {
    Navigator.pop(context);

    final itemId = widget.item['id'] as String?;
    if (itemId == null) return;

    try {
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.updateItemPriority(itemId, priority);

      if (mounted) {
        setState(() {
          _priority = priority;
        });
        showConfirmationSnackBar(context, 'Priority updated');
      }
    } catch (e) {
      if (mounted) {
        showWarningSnackBar(context, 'Failed to update priority: $e');
      }
    }
  }

  void _showStatusPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Change Status', style: TextStyle(fontSize: 15)),
        actions: [
          _buildStatusAction('unread'),
          _buildStatusAction('in_progress'),
          _buildStatusAction('read'),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(fontSize: 15)),
        ),
      ),
    );
  }

  CupertinoActionSheetAction _buildStatusAction(String status) {
    final isSelected = _status == status;
    final theme = Theme.of(context);
    return CupertinoActionSheetAction(
      onPressed: () => _updateStatus(status),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getStatusIcon(status),
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              _getStatusLabel(status),
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.checkmark,
                size: 16,
                color: theme.colorScheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(String status) async {
    Navigator.pop(context);

    final itemId = widget.item['id'] as String?;
    if (itemId == null) return;

    try {
      final syncEngine = ref.read(syncEngineProvider);
      await syncEngine.updateItemStatus(itemId, status);

      if (mounted) {
        setState(() {
          _status = status;
        });
        showConfirmationSnackBar(
          context,
          'Marked as ${_getStatusLabel(status).toLowerCase()}',
        );
      }
    } catch (e) {
      if (mounted) {
        showWarningSnackBar(context, 'Failed to update status: $e');
      }
    }
  }

  void _showEditTagsSheet() {
    final tempTags = List<String>.from(
      _tags
          .where(
            (tag) => tag.isNotEmpty && tag != '[]' && tag != '[' && tag != ']',
          )
          .toList(),
    );
    final textController = TextEditingController();

    showCupertinoModalPopup(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.outline.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      Text(
                        'Edit Tags',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () async {
                          final itemId = widget.item['id'] as String?;
                          if (itemId != null) {
                            try {
                              final syncEngine = ref.read(syncEngineProvider);
                              await syncEngine.updateItemTags(itemId, tempTags);
                              if (mounted) {
                                setState(() {
                                  _tags = tempTags;
                                });
                                Navigator.of(this.context).pop();
                                showConfirmationSnackBar(
                                  this.context,
                                  'Tags updated',
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                showWarningSnackBar(
                                  this.context,
                                  'Failed to update tags: $e',
                                );
                              }
                            }
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoTextField(
                          controller: textController,
                          placeholder: 'Add a tag...',
                          onSubmitted: (value) {
                            final cleanValue = value.trim().toLowerCase();
                            if (cleanValue.isNotEmpty &&
                                !tempTags.contains(cleanValue)) {
                              setModalState(() {
                                tempTags.add(cleanValue);
                              });
                              textController.clear();
                            }
                          },
                        ),
                      ),
                      CupertinoButton(
                        child: const Icon(CupertinoIcons.add),
                        onPressed: () {
                          final value = textController.text
                              .trim()
                              .toLowerCase();
                          if (value.isNotEmpty && !tempTags.contains(value)) {
                            setModalState(() {
                              tempTags.add(value);
                            });
                            textController.clear();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: tempTags.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  CupertinoIcons.tag,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No tags yet',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                      decoration: TextDecoration.none,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Add a few to organize this item',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                      decoration: TextDecoration.none,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: tempTags
                              .where((t) => t.isNotEmpty && t != '[]')
                              .length,
                          itemBuilder: (context, index) {
                            final validTags = tempTags
                                .where((t) => t.isNotEmpty && t != '[]')
                                .toList();
                            if (index >= validTags.length) {
                              return const SizedBox.shrink();
                            }
                            final tag = validTags[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.outline.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.tag,
                                    size: 16,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      tag,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    child: Icon(
                                      CupertinoIcons.xmark_circle_fill,
                                      size: 20,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    onPressed: () {
                                      setModalState(() {
                                        tempTags.remove(tag);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final url = widget.item['url'] as String? ?? '';
    final isXUrl = url.contains('x.com') || url.contains('twitter.com');
    final hasImage = widget.item['thumbnailUrl'] != null || isXUrl;

    final actionBackground = hasImage
        ? Colors.black.withValues(alpha: 0.45)
        : theme.colorScheme.surfaceContainerHighest;
    final actionForeground = hasImage
        ? Colors.white
        : theme.colorScheme.onSurface;

    final createdLabel = widget.item['createdAt'] != null
        ? 'Added ${_formatDate(widget.item['createdAt'] as int)}'
        : 'Added';
    final metaLine =
        '$createdLabel  ·  ${widget.item['estimatedReadTime'] ?? 0} min read';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            expandedHeight: hasImage ? 300 : null,
            pinned: true,
            backgroundColor: theme.colorScheme.surface,
            surfaceTintColor: Colors.transparent,
            iconTheme: IconThemeData(color: actionForeground),
            actionsIconTheme: IconThemeData(color: actionForeground),
            flexibleSpace: hasImage
                ? FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (widget.item['thumbnailUrl'] != null)
                          CachedNetworkImage(
                            imageUrl: widget.item['thumbnailUrl'] as String,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                            ),
                            errorWidget: (context, url, error) =>
                                _buildDefaultImage(theme, isXUrl),
                          )
                        else if (isXUrl)
                          _buildDefaultImage(theme, isXUrl),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.7),
                                Colors.black.withValues(alpha: 0.25),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.4, 0.7],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(item: widget.item),
                    ),
                  );
                },
                style: IconButton.styleFrom(
                  backgroundColor: actionBackground,
                  foregroundColor: actionForeground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(40, 40),
                  maximumSize: const Size(40, 40),
                ),
                icon: const Icon(CupertinoIcons.bubble_left, size: 20),
              ),
              IconButton(
                onPressed: _toggleArchive,
                style: IconButton.styleFrom(
                  backgroundColor: actionBackground,
                  foregroundColor: actionForeground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(40, 40),
                  maximumSize: const Size(40, 40),
                ),
                icon: Icon(
                  _status == 'archived'
                      ? CupertinoIcons.archivebox_fill
                      : CupertinoIcons.archivebox,
                  size: 20,
                ),
              ),
              IconButton(
                onPressed: _shareItem,
                style: IconButton.styleFrom(
                  backgroundColor: actionBackground,
                  foregroundColor: actionForeground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  minimumSize: const Size(40, 40),
                  maximumSize: const Size(40, 40),
                ),
                icon: const Icon(CupertinoIcons.share, size: 20),
              ),
              if (_isDeleting)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CupertinoActivityIndicator(),
                )
              else
                IconButton(
                  onPressed: _deleteItem,
                  style: IconButton.styleFrom(
                    backgroundColor: actionBackground,
                    foregroundColor: actionForeground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    minimumSize: const Size(40, 40),
                    maximumSize: const Size(40, 40),
                  ),
                  icon: const Icon(CupertinoIcons.trash, size: 20),
                ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Text(
                      (widget.item['type'] as String? ?? '').toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: context.textTertiary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _showEditPrioritySheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: context.divider),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_priority == 'high') ...[
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: context.accentText,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              _priority.toUpperCase(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _priority == 'high'
                                    ? context.accentText
                                    : context.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              size: 12,
                              color: context.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _showStatusPicker,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: context.divider),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(_status),
                              size: 14,
                              color: _status == 'read'
                                  ? context.accentText
                                  : context.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _getStatusLabel(_status).toUpperCase(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _status == 'read'
                                    ? context.accentText
                                    : context.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              CupertinoIcons.chevron_down,
                              size: 12,
                              color: context.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  widget.item['title'] ?? 'No Title',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                _MetaRow(icon: CupertinoIcons.calendar, text: metaLine),
                if (url.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _launchUrl(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: context.divider),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.link,
                            size: 14,
                            color: context.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              url,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: context.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _showEditTagsSheet,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.divider),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.tag,
                          size: 16,
                          color: context.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: _buildTagChips()),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 16,
                          color: context.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _launchUrl(context),
                        icon: const Icon(CupertinoIcons.compass, size: 16),
                        label: const Text('Open Original'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _loadContent();

                          final url = widget.item['url'] as String?;
                          final title =
                              widget.item['title'] as String? ?? 'Content';
                          if (url != null && url.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    WebViewScreen(url: url, title: title),
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          CupertinoIcons.arrow_down_circle,
                          size: 16,
                        ),
                        label: const Text('Load Content'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultImage(ThemeData theme, bool isXUrl) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      child: Center(
        child: isXUrl
            ? Image.asset(
                'assets/images/x-img.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/fallback.png',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : Image.asset(
                'assets/images/fallback.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
      ),
    );
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final bool isLink;

  const _MetaRow({
    required this.icon,
    required this.text,
    this.onTap,
    this.isLink = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.textTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isLink ? context.primaryFill : context.textSecondary,
                decoration: null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
