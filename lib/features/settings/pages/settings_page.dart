import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/tracker_provider.dart';
import '../../../shared/widgets/page_header_card.dart';
import '../../../providers/settings_provider.dart';

/// Halaman preferensi akun dan tema aplikasi.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onSignOut,
    this.accountName,
    this.accountEmail,
    this.cloudSyncError,
  });

  final Future<void> Function() onSignOut;
  final String? accountName;
  final String? accountEmail;
  final String? cloudSyncError;

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out of PlayTrack?'),
        content: const Text('Your account will be signed out on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) await onSignOut();
  }

  /// Pull-to-refresh retries cloud synchronization for the saved tracker.
  Future<void> _refreshSettings(BuildContext context) async {
    final tracker = context.read<TrackerProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await tracker.load();
      final syncError = tracker.syncError;
      if (syncError == null) {
        _showRefreshFeedback(
          messenger,
          message: 'Tracker refreshed. Cloud sync is up to date.',
          color: Colors.green.shade700,
        );
      } else {
        _showRefreshFeedback(
          messenger,
          message: syncError,
          color: Colors.red.shade700,
          icon: Icons.cloud_off_outlined,
        );
      }
    } catch (_) {
      _showRefreshFeedback(
        messenger,
        message: 'Could not refresh tracker data. Please try again.',
        color: Colors.red.shade700,
        icon: Icons.error_outline_rounded,
      );
    }
  }

  void _showRefreshFeedback(
    ScaffoldMessengerState messenger, {
    required String message,
    required Color color,
    IconData icon = Icons.check_circle_outline_rounded,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final gameCount = context.watch<TrackerProvider>().entries.length;
    final colors = Theme.of(context).colorScheme;
    final displayName = accountName?.trim().isNotEmpty == true
        ? accountName!.trim()
        : 'PlayTrack account';
    final initial = displayName == 'PlayTrack account'
        ? 'P'
        : displayName.characters.first.toUpperCase();

    return RefreshIndicator(
      onRefresh: () => _refreshSettings(context),
      child: ScrollConfiguration(
        behavior: const _NoStretchScrollBehavior(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 36),
              sliver: SliverList.list(
                children: [
                  const PageHeaderCard(
                    eyebrow: 'PERSONALIZE',
                    title: 'Settings',
                    subtitle: 'Make PlayTrack yours',
                    icon: Icons.tune_rounded,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundColor: colors.secondary,
                        foregroundColor: colors.onSecondary,
                        child: Text(
                          initial,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      title: Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          '$gameCount ${gameCount == 1 ? 'game' : 'games'} in library${accountEmail == null ? '' : '\n${accountEmail!}'}',
                        ),
                      ),
                      isThreeLine: accountEmail != null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _confirmSignOut(context),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign out'),
                    ),
                  ),
                  if (cloudSyncError != null) ...[
                    const SizedBox(height: 12),
                    _CloudSyncNotice(message: cloudSyncError!),
                  ],
                  const SizedBox(height: 30),
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: SwitchListTile(
                      title: const Text('Dark theme'),
                      subtitle: Text(
                        settings.isDark
                            ? 'Dark theme is on'
                            : 'Dark theme is off',
                      ),
                      secondary: Icon(
                        settings.isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: colors.secondary,
                      ),
                      value: settings.isDark,
                      onChanged: settings.setDark,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'About PlayTrack',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      title: const Text('Version'),
                      trailing: Text(
                        '1.0.0',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Prevents Android's overscroll gesture from stretching the Settings page.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Status sinkronisasi tertunda memakai warna amber yang informatif, bukan alarm.
class _CloudSyncNotice extends StatelessWidget {
  const _CloudSyncNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? const Color(0xFF342B1D) : const Color(0xFFFFF2D8),
      child: ListTile(
        leading: const Icon(
          Icons.cloud_sync_outlined,
          color: Color(0xFFB77911),
        ),
        title: const Text('Cloud sync pending'),
        subtitle: Text(message),
      ),
    );
  }
}
