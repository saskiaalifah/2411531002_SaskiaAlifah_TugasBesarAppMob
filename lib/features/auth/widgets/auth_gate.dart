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
class AuthGate extends StatelessWidget {
  AuthGate({super.key, AuthService? authService})
    : _authService = authService ?? AuthService();

  final AuthService _authService;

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
                child: Text('Sesi akun gagal dimuat: ${snapshot.error}'),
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
  final AuthService authService;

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
      ]);
      if (!mounted) return;
      setState(() {
        _catalog = results[0] as List<Game>;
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
              loading: _loading,
              error: _error,
              onRetry: () => _load(refresh: true),
              onOpenCatalog: () => setState(() => _tab = 1),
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

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: IndexedStack(index: _tab, children: pages),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (index) => setState(() => _tab = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmark_border_rounded),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  label: 'Pengaturan',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
