import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:playtrack_1002/data/models/game.dart';
import 'package:playtrack_1002/data/repositories/cloud_tracker_repository.dart';
import 'package:playtrack_1002/firebase_options.dart';
import 'package:playtrack_1002/main.dart' as playtrack;
import 'package:playtrack_1002/providers/settings_provider.dart';
import 'package:provider/provider.dart';

/// Integration test auth untuk Android Emulator dan Firebase Emulator Suite.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('user can register, access app, then sign out', (tester) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
    await FirebaseAuth.instance.signOut();

    final settings = SettingsProvider();
    await settings.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: const playtrack.PlayTrackApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    final testEmail =
        'playtrack-${DateTime.now().microsecondsSinceEpoch}@example.test';

    await tester.ensureVisible(
      find.text('New to PlayTrack? Create an account'),
    );
    await tester.tap(find.text('New to PlayTrack? Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'PlayTrack Test');
    await tester.enterText(find.byType(TextFormField).at(1), testEmail);
    await tester.enterText(find.byType(TextFormField).at(2), 'testpass123');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Create account'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    for (
      var attempt = 0;
      attempt < 15 && find.byType(NavigationBar).evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(seconds: 1));
    }

    final authScreenText = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .join(' | ');
    expect(
      find.byType(NavigationBar),
      findsOneWidget,
      reason:
          'The app did not leave authentication. Visible text: $authScreenText',
    );

    // Pastikan repository dapat menyimpan tracker dengan aturan pemilik aktif.
    final user = FirebaseAuth.instance.currentUser!;
    final cloudTracker = CloudTrackerRepository(userId: user.uid);
    await cloudTracker.save(
      const TrackedGame(
        gameId: 999999,
        status: PlayStatus.playing,
        hours: 2.5,
        rating: 4,
        note: 'Emulator integration check',
      ),
    );
    final cloudDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tracked_games')
        .doc('999999')
        .get();
    expect(cloudDocument.data()?['status'], 'playing');
    await cloudTracker.remove(999999);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text(testEmail), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Welcome back'), findsOneWidget);

    // Coba sesi baru dengan akun yang barusan dibuat, bukan hanya keluar.
    await tester.enterText(find.byType(TextFormField).at(0), testEmail);
    await tester.enterText(find.byType(TextFormField).at(1), 'testpass123');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Sign in to PlayTrack'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in to PlayTrack'));
    for (
      var attempt = 0;
      attempt < 15 && find.byType(NavigationBar).evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(FirebaseAuth.instance.currentUser?.email, testEmail);
  });
}
