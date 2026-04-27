import 'dart:async';
import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/firestore_service.dart';

class GoalProvider with ChangeNotifier {
  final FirestoreService _firestoreService;
  String? _userId;
  List<Goal> _goals = [];
  Timer? _displayTimer;
  StreamSubscription? _goalsSub;

  List<Goal> get goals => _goals;

  GoalProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  /// Test-only constructor: pre-populate goals without Firestore stream.
  @visibleForTesting
  GoalProvider.withGoals(List<Goal> goals,
      {FirestoreService? firestoreService, String? userId})
      : _firestoreService = firestoreService ?? FirestoreService(),
        _goals = goals,
        _userId = userId;

  void setUser(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _goalsSub?.cancel();
    _goals = [];
    _stopDisplayTimer();

    if (userId != null) {
      _goalsSub = _firestoreService.goalsStream(userId).listen((goals) {
        _goals = goals;
        _updateDisplayTimer();
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  /// Display timer: refreshes UI every second so running clocks tick.
  /// Does NOT write to Firestore -- purely visual.
  void _updateDisplayTimer() {
    final hasRunning = _goals.any((g) => g.isRunning);
    if (hasRunning && _displayTimer == null) {
      _displayTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => notifyListeners(),
      );
    } else if (!hasRunning && _displayTimer != null) {
      _stopDisplayTimer();
    }
  }

  void _stopDisplayTimer() {
    _displayTimer?.cancel();
    _displayTimer = null;
  }

  Future<void> addGoal(String title) async {
    if (_userId == null) return;
    final goal = Goal(
      title: title,
      creationDate: DateTime.now(),
      userId: _userId,
    );
    await _firestoreService.addGoal(_userId!, goal);
  }

  Future<void> removeGoal(String goalId) async {
    if (_userId == null) return;
    await _firestoreService.deleteGoal(_userId!, goalId);
  }

  /// Complete a goal. Once completed, it's permanent — no uncompleting.
  Future<void> completeGoal(String goalId) async {
    if (_userId == null) return;
    final goal = _goals.firstWhere((g) => g.id == goalId);
    if (goal.isCompleted) return; // Already done, no going back

    // Stop the timer if it's running
    if (goal.isRunning) {
      final totalMs = goal.elapsed.inMilliseconds;
      goal.isRunning = false;
      goal.accumulatedMs = totalMs;
      goal.lastStartedAt = null;
      await _firestoreService.stopTimer(_userId!, goalId, totalMs);
      _updateDisplayTimer();
    }

    goal.isCompleted = true;
    notifyListeners();
    await _firestoreService.toggleCompleted(_userId!, goalId, true);
  }

  /// Start the timer. Once started, it runs until the goal is completed — no pausing.
  Future<void> startTimer(String goalId) async {
    if (_userId == null) return;
    final goal = _goals.firstWhere((g) => g.id == goalId);
    if (goal.isRunning || goal.isCompleted) return;

    goal.isRunning = true;
    goal.lastStartedAt = DateTime.now();
    _updateDisplayTimer();
    notifyListeners();
    await _firestoreService.startTimer(_userId!, goalId);
  }

  /// Check if a goal can be deleted (never started).
  bool canDelete(Goal goal) {
    return !goal.isRunning &&
        !goal.isCompleted &&
        goal.accumulatedMs == 0 &&
        goal.lastStartedAt == null;
  }

  Future<void> editGoalTitle(String goalId, String newTitle) async {
    if (_userId == null) return;
    final goal = _goals.firstWhere((g) => g.id == goalId);
    goal.title = newTitle;
    notifyListeners();
    await _firestoreService.updateGoalTitle(_userId!, goalId, newTitle);
  }

  String formattedDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  void dispose() {
    _stopDisplayTimer();
    _goalsSub?.cancel();
    super.dispose();
  }
}
