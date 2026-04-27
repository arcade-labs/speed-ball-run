import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speed_ball_run/providers/goal_provider.dart';
import 'package:speed_ball_run/services/firestore_service.dart';

void main() {
  group('GoalProvider', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreService firestoreService;
    late GoalProvider goalProvider;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      firestoreService = FirestoreService(firestore: fakeFirestore);
      goalProvider = GoalProvider(firestoreService: firestoreService);
      goalProvider.setUser('test-user');
    });

    tearDown(() {
      goalProvider.dispose();
    });

    test('should complete a goal permanently', () async {
      await goalProvider.addGoal('Learn Flutter');
      await Future.delayed(Duration.zero);

      final goalId = goalProvider.goals.first.id!;

      await goalProvider.completeGoal(goalId);
      expect(goalProvider.goals.first.isCompleted, isTrue);

      // Completing again should not change anything (already done)
      await goalProvider.completeGoal(goalId);
      expect(goalProvider.goals.first.isCompleted, isTrue);
    });

    test('should only allow delete for never-started goals', () async {
      await goalProvider.addGoal('New Goal');
      await Future.delayed(Duration.zero);

      final goal = goalProvider.goals.first;
      expect(goalProvider.canDelete(goal), isTrue);

      // Start the timer
      await goalProvider.startTimer(goal.id!);
      expect(goalProvider.canDelete(goalProvider.goals.first), isFalse);
    });

    test('should edit goal title', () async {
      await goalProvider.addGoal('Old Title');
      await Future.delayed(Duration.zero);

      final goalId = goalProvider.goals.first.id!;
      await goalProvider.editGoalTitle(goalId, 'New Title');
      expect(goalProvider.goals.first.title, equals('New Title'));
    });
  });
}
