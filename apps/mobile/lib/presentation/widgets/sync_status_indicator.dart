import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sync/sync_engine.dart';
import '../../providers/data_providers.dart';
import '../theme/app_theme.dart';

class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncEngine = ref.watch(syncEngineProvider);

    return StreamBuilder<SyncStatus>(
      stream: syncEngine.syncStatusStream,
      initialData: syncEngine.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data ?? SyncStatus.idle;
        final color = switch (status) {
          SyncStatus.idle => context.accentText,
          SyncStatus.error => Theme.of(context).colorScheme.error,
          SyncStatus.syncing || SyncStatus.offline => context.textSecondary,
        };

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: context.surfaceElevated,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: context.divider, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusIcon(status, color),
              const SizedBox(width: 6),
              Text(
                _getStatusText(status),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusIcon(SyncStatus status, Color color) {
    switch (status) {
      case SyncStatus.syncing:
        return SizedBox(
          width: 13,
          height: 13,
          child: CupertinoActivityIndicator(radius: 6, color: color),
        );
      case SyncStatus.offline:
        return Icon(CupertinoIcons.wifi_slash, size: 14, color: color);
      case SyncStatus.error:
        return Icon(
          CupertinoIcons.exclamationmark_triangle,
          size: 14,
          color: color,
        );
      case SyncStatus.idle:
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );
    }
  }

  String _getStatusText(SyncStatus status) {
    switch (status) {
      case SyncStatus.syncing:
        return 'Syncing...';
      case SyncStatus.offline:
        return 'Offline';
      case SyncStatus.error:
        return 'Sync Error';
      case SyncStatus.idle:
        return 'Synced';
    }
  }
}
