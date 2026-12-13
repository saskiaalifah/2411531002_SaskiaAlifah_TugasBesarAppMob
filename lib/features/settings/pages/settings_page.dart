import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../providers/settings_provider.dart';

/// Halaman preferensi yang menyimpan tema dan pilihan tata letak.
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
        title: const Text('Keluar dari PlayTrack?'),
        content: const Text('Sesi akun akan diakhiri di perangkat ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) await onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final colors = Theme.of(context).colorScheme;

    return CustomScrollView(
      slivers: [
        const SliverAppBar(pinned: true, title: Text('Pengaturan')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          sliver: SliverList.list(
            children: [
              Card(
                child: ListTile(
                  leading: SvgPicture.asset(
                    'assets/images/playtrack_logo.svg',
                    width: 48,
                    height: 48,
                  ),
                  title: const Text('PlayTrack 1002'),
                  subtitle: const Text('Katalog dan tracker game free-to-play'),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.person_outline,
                          color: colors.primary,
                        ),
                      ),
                      title: Text(accountName ?? 'Akun PlayTrack'),
                      subtitle: Text(accountEmail ?? 'Email tidak tersedia'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.logout, color: colors.error),
                      title: const Text('Keluar'),
                      onTap: () => _confirmSignOut(context),
                    ),
                  ],
                ),
              ),
              if (cloudSyncError != null) ...[
                const SizedBox(height: 12),
                Card(
                  color: colors.errorContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.cloud_off_outlined,
                      color: colors.onErrorContainer,
                    ),
                    title: Text(
                      'Sinkronisasi cloud tertunda',
                      style: TextStyle(color: colors.onErrorContainer),
                    ),
                    subtitle: Text(
                      cloudSyncError!,
                      style: TextStyle(color: colors.onErrorContainer),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Tampilan',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Card(
                child: SwitchListTile.adaptive(
                  value: settings.isDark,
                  onChanged: settings.setDark,
                  secondary: Icon(
                    settings.isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Tema gelap'),
                  subtitle: Text(
                    settings.isDark
                        ? 'Tema gelap sedang digunakan'
                        : 'Tema terang menjadi tampilan bawaan',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const SizedBox(height: 24),
              Text(
                'Tata letak koleksi',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.grid_view_rounded),
                        label: Text('Grid'),
                      ),
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_list_rounded),
                        label: Text('List'),
                      ),
                    ],
                    selected: {settings.isGrid},
                    onSelectionChanged: (selection) => context
                        .read<SettingsProvider>()
                        .setGrid(selection.first),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Tentang PlayTrack',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.sports_esports_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('PlayTrack'),
                  subtitle: const Text('Mencatat progres game favoritmu'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
