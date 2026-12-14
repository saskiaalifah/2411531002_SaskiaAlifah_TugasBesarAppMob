import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/models/game.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../data/repositories/cloud_tracker_repository.dart';
import '../../../data/repositories/tracker_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/game_api_service.dart';
import '../../../data/services/playtrack_database.dart';
import '../../../providers/tracker_provider.dart';
import '../../catalog/pages/catalog_page.dart';
import '../../home/pages/home_page.dart';
import '../../library/pages/library_page.dart';
import '../../settings/pages/settings_page.dart';
import '../pages/auth_page.dart';

/// Gerbang aplikasi: sesi Firebase menentukan halaman login atau halaman utama.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authService});

  final AuthOperations? authService;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthOperations _authService = widget.authService ?? AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not restore your session: ${snapshot.error}',
                ),
              ),
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return AuthPage(authService: _authService);
        return _AuthenticatedPlayTrack(
          key: ValueKey(user.uid),
          user: user,
          authService: _authService,
        );
      },
    );
  }
}

/// Shell aplikasi hanya dibuat setelah pengguna berhasil masuk.
class _AuthenticatedPlayTrack extends StatefulWidget {
  const _AuthenticatedPlayTrack({
    super.key,
    required this.user,
    required this.authService,
  });

  final User user;
  final AuthOperations authService;

  @override
  State<_AuthenticatedPlayTrack> createState() =>
      _AuthenticatedPlayTrackState();
}

class _AuthenticatedPlayTrackState extends State<_AuthenticatedPlayTrack> {
  final _database = PlayTrackDatabase.instance;
  late final _games = GameRepository(GameApiService(), _database);
  late final _tracker = TrackerRepository(_database, userId: widget.user.uid);
  late final _cloudTracker = CloudTrackerRepository(userId: widget.user.uid);
  late final _trackerProvider = TrackerProvider(
    _tracker,
    cloudRepository: _cloudTracker,
  );
  List<Game> _catalog = [];
  List<Game> _popularGames = [];
  bool _loading = true;
  bool _usingOfflineCache = false;
  Object? _error;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _games.getGames(refresh: refresh),
        _trackerProvider.load(),
        _games.getPopularGames(refresh: refresh),
      ]);
      if (!mounted) return;
      setState(() {
        _catalog = results[0] as List<Game>;
        _popularGames = results[2] as List<Game>;
        _usingOfflineCache = _games.servedFromOfflineCache;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _saveEntry(TrackedGame entry) => _trackerProvider.save(entry);

  Future<void> _removeEntry(int gameId) => _trackerProvider.remove(gameId);

  @override
  void dispose() {
    _trackerProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TrackerProvider>.value(
      value: _trackerProvider,
      child: Consumer<TrackerProvider>(
        builder: (context, tracker, _) {
          final entries = tracker.entries;
          final pages = [
            HomePage(
              games: _catalog,
              popularGames: _popularGames,
              accountName: widget.user.displayName?.trim().isNotEmpty == true
                  ? widget.user.displayName
                  : widget.user.email,
              loading: _loading,
              error: _error,
              onRetry: () => _load(refresh: true),
              onOpenCatalog: () => setState(() => _tab = 1),
              onOpenLibrary: () => setState(() => _tab = 2),
              onSave: _saveEntry,
              onRemove: _removeEntry,
            ),
            CatalogPage(
              games: _catalog,
              entries: entries,
              loading: _loading,
              error: _error,
              usingOfflineCache: _usingOfflineCache,
              onRetry: () => _load(refresh: true),
              onSave: _saveEntry,
              onRemove: _removeEntry,
            ),
            LibraryPage(
              games: _catalog,
              onSave: _saveEntry,
              onRemove: _removeEntry,
            ),
            SettingsPage(
              accountEmail: widget.user.email,
              accountName: widget.user.displayName,
              cloudSyncError: tracker.syncError,
              onSignOut: widget.authService.signOut,
            ),
          ];

          const destinations = [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              label: 'Catalog',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ];

          // Layar lebar memakai rail di samping, ponsel memakai nav bawah.
          return LayoutBuilder(
            builder: (context, constraints) {
              final useRail = constraints.maxWidth >= 840;
              return Scaffold(
                body: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      if (useRail)
                        NavigationRail(
                          selectedIndex: _tab,
                          labelType: NavigationRailLabelType.all,
                          onDestinationSelected: (index) =>
                              setState(() => _tab = index),
                          destinations: [
                            for (final destination in destinations)
                              NavigationRailDestination(
                                icon: destination.icon,
                                selectedIcon:
                                    destination.selectedIcon ??
                                    destination.icon,
                                label: Text(destination.label),
                              ),
                          ],
                        ),
                      Expanded(
                        child: IndexedStack(index: _tab, children: pages),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: useRail
                    ? null
                    : _PlayTrackBottomBar(
                        selectedIndex: _tab,
                        onSelected: (index) => setState(() => _tab = index),
                        labels: const [
                          'Home',
                          'Catalog',
                          'Library',
                          'Settings',
                        ],
                        icons: const [
                          Icons.grid_view_rounded,
                          Icons.explore_outlined,
                          Icons.bookmark_border_rounded,
                          Icons.settings_outlined,
                        ],
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Bottom bar memakai label dan pill aktif supaya posisi pengguna selalu jelas.
class _PlayTrackBottomBar extends StatelessWidget {
  const _PlayTrackBottomBar({
    required this.selectedIndex,
    required this.onSelected,
    required this.labels,
    required this.icons,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<String> labels;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var index = 0; index < labels.length; index++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: selectedIndex == index,
                    label: labels[index],
                    child: Tooltip(
                      message: labels[index],
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => onSelected(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 54,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: selectedIndex == index
                                      ? colors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(
                                  icons[index],
                                  color: selectedIndex == index
                                      ? colors.onPrimary
                                      : colors.onSurfaceVariant,
                                  size: 23,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labels[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: selectedIndex == index
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                      fontWeight: selectedIndex == index
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
