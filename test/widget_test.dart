import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtrack_1002/data/models/game.dart';
import 'package:playtrack_1002/data/services/auth_service.dart';
import 'package:playtrack_1002/features/auth/pages/auth_page.dart';

void main() {
  test('Game model parses FreeToGame catalog data', () {
    final game = Game.fromJson({
      'id': 100,
      'title': 'Demo Game',
      'thumbnail': 'https://example.test/game.jpg',
      'short_description': 'Contoh deskripsi',
      'game_url': 'https://example.test',
      'genre': 'RPG',
      'platform': 'PC (Windows)',
      'publisher': 'Studio Contoh',
      'developer': 'Studio Contoh',
      'release_date': '2026-01-01',
    });

    expect(game.id, 100);
    expect(game.title, 'Demo Game');
    expect(game.genre, 'RPG');
    expect(game.platform, 'PC (Windows)');
  });

  testWidgets('auth form switches to account creation mode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AuthPage(authService: _FakeAuthOperations())),
    );

    expect(find.text('Sign in to PlayTrack'), findsOneWidget);
    await tester.ensureVisible(
      find.text('New to PlayTrack? Create an account'),
    );
    await tester.tap(find.text('New to PlayTrack? Create an account'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
  });
}

/// Fake auth mencegah widget test menghubungi Firebase atau jaringan.
class _FakeAuthOperations implements AuthOperations {
  @override
  Stream<User?> get authStateChanges => const Stream<User?>.empty();

  @override
  String messageFor(Object error) => 'Auth test error';

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}
