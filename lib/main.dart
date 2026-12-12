import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/models/game.dart';
import 'data/repositories/game_repository.dart';
import 'data/repositories/tracker_repository.dart';
import 'data/services/game_api_service.dart';
import 'data/services/playtrack_database.dart';
import 'features/catalog/pages/catalog_page.dart';
import 'features/home/pages/home_page.dart';
import 'features/library/pages/library_page.dart';
import 'features/settings/pages/settings_page.dart';
import 'providers/settings_provider.dart';
import 'providers/tracker_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsProvider();
  await settings.load();
  runApp(
    ChangeNotifierProvider.value(value: settings, child: const PlayTrackApp()),
  );
}

class PlayTrackApp extends StatelessWidget {
  const PlayTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'PlayTrack 1002',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      home: const PlayTrackShell(),
    );
  }
}

/// Shell mempertahankan state katalog dan tracker ketika tab berganti.
class PlayTrackShell extends StatefulWidget {
  const PlayTrackShell({super.key});
  @override
  State<PlayTrackShell> createState() => _PlayTrackShellState();
}

class _PlayTrackShellState extends State<PlayTrackShell> {
  final _database = PlayTrackDatabase.instance;
  late final _games = GameRepository(GameApiService(), _database);
  late final _tracker = TrackerRepository(_database);
  late final _trackerProvider = TrackerProvider(_tracker);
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

  Future<void> _saveEntry(TrackedGame entry) async =>
      _trackerProvider.save(entry);

  Future<void> _removeEntry(int gameId) async =>
      _trackerProvider.remove(gameId);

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
            const SettingsPage(),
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
