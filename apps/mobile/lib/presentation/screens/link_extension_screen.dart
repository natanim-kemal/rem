import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class LinkExtensionScreen extends ConsumerStatefulWidget {
  const LinkExtensionScreen({super.key});

  @override
  ConsumerState<LinkExtensionScreen> createState() =>
      _LinkExtensionScreenState();
}

class _LinkExtensionScreenState extends ConsumerState<LinkExtensionScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _isRevoking = false;
  String? _error;
  String? _successMessage;
  List<dynamic> _linkedDevices = [];

  @override
  void initState() {
    super.initState();
    _loadLinkedDevices();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _loadLinkedDevices() async {
    try {
      final convex = ref.read(convexClientProvider);
      final devices = await convex.query('pairing:getLinkedDevices');
      setState(() {
        _linkedDevices = devices ?? [];
      });
    } catch (e) {
      return;
    }
  }

  String _generateRefreshSecret() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> _approvePairing() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _error = 'Please enter a code');
      return;
    }

    if (!RegExp(r'^[A-Z0-9]{4}-[A-Z0-9]{4}$').hasMatch(code)) {
      setState(() => _error = 'Invalid code format. Expected: XXXX-XXXX');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _successMessage = null;
    });

    try {
      final convex = ref.read(convexClientProvider);
      final token = convex.authToken;

      if (token == null) {
        setState(() {
          _isLoading = false;
          _error = 'You must be signed in to link an extension.';
        });
        return;
      }

      final result = await convex.mutation('pairing:approvePairing', {
        'code': code,
        'deviceName': 'Browser Extension',
        'token': token,
        'refreshSecret': _generateRefreshSecret(),
      });

      if (result is Map && result.containsKey('error')) {
        setState(() {
          _isLoading = false;
          _error = result['error']?.toString() ?? 'Pairing failed';
        });
        return;
      }

      setState(() {
        _isLoading = false;
        _successMessage = 'Device linked successfully!';
      });

      _codeController.clear();
      await _loadLinkedDevices();

      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _successMessage = null);
      }
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.toLowerCase().contains('invalid') ||
          errorMsg.toLowerCase().contains('not found') ||
          errorMsg.toLowerCase().contains('expired') ||
          errorMsg.toLowerCase().contains('already')) {
        errorMsg = 'Invalid or expired code. Please check and try again.';
      }
      setState(() {
        _isLoading = false;
        _error = errorMsg;
      });
    }
  }

  Future<void> _revokeAllDevices() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revoke All Devices'),
        content: const Text(
          'This will disconnect all linked browser extensions. They will need to be re-linked to access your account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Revoke All',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isRevoking = true);
    try {
      final convex = ref.read(convexClientProvider);
      await convex.mutation('pairing:revokeAllDevices');
      await _loadLinkedDevices();
      setState(() {
        _isRevoking = false;
        _successMessage = 'All devices revoked successfully';
      });
    } catch (e) {
      setState(() {
        _isRevoking = false;
        _error = e.toString();
      });
    }
  }

  String _formatExpiry(int expiryTimestamp) {
    final expiry = DateTime.fromMillisecondsSinceEpoch(expiryTimestamp);
    final now = DateTime.now();
    final diff = expiry.difference(now);

    if (diff.isNegative) return 'Expired';
    if (diff.inDays > 0) return '${diff.inDays}d left';
    if (diff.inHours > 0) return '${diff.inHours}h left';
    return '${diff.inMinutes}m left';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Link Extension')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadLinkedDevices,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Link your browser',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Connect the rem browser extension to your account in two short steps.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _StepCard(
                number: 1,
                icon: CupertinoIcons.compass,
                title: 'Open the extension',
                body:
                    'Click the rem icon in your browser and choose "Link Mobile App".',
              ),
              const SizedBox(height: 12),
              _StepCard(
                number: 2,
                icon: CupertinoIcons.number,
                title: 'Enter the pairing code',
                body:
                    'Copy the 8-character code from the extension and paste it below.',
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.divider),
                ),
                child: TextField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Pairing Code',
                    hintText: 'XXXX-XXXX',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.link),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              if (_successMessage != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: context.accentText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _successMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _approvePairing,
                  child: _isLoading
                      ? const CupertinoActivityIndicator()
                      : const Text('Link Device'),
                ),
              ),
              if (_linkedDevices.isNotEmpty) ...[
                const SizedBox(height: 32),
                Text('Connected Devices', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: context.divider),
                  ),
                  child: Column(
                    children: [
                      ...List.generate(_linkedDevices.length, (index) {
                        final device = _linkedDevices[index];
                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: context.surfaceElevated,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.check_mark_circled,
                              color: context.accentText,
                              size: 20,
                            ),
                          ),
                          title: const Text('Browser Extension'),
                          subtitle: Text(
                            'Expires: ${_formatExpiry((device['expiresAt'] as num).toInt())}',
                          ),
                        );
                      }),
                      const Divider(height: 1),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: context.surfaceElevated,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            CupertinoIcons.delete,
                            color: theme.colorScheme.error,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'Revoke All Devices',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        onTap: _isRevoking ? null : _revokeAllDevices,
                      ),
                    ],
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

class _StepCard extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String body;

  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 20, color: context.textSecondary),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: context.accentText,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.surface,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: TextStyle(
                        color: context.onPrimaryFill,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
