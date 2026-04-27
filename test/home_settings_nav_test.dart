import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:speed_ball_run/providers/auth_provider.dart' show AuthProvider;
import 'package:speed_ball_run/providers/goal_provider.dart';
import 'package:speed_ball_run/screens/home_screen.dart';
import 'package:speed_ball_run/services/firestore_service.dart';

import 'helpers/mock_auth_provider.dart';

void main() {
  testWidgets('home gear icon navigates to /settings', (tester) async {
    final firestoreService =
        FirestoreService(firestore: FakeFirebaseFirestore());
    final goalProvider =
        GoalProvider.withGoals([], firestoreService: firestoreService);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
        GoRoute(
          path: '/settings',
          builder: (_, __) =>
              const Scaffold(body: Center(child: Text('STUB SETTINGS'))),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: MockAuthProvider()),
          ChangeNotifierProvider<GoalProvider>.value(value: goalProvider),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    expect(find.text('Goals'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text('STUB SETTINGS'), findsOneWidget);
  });
}
