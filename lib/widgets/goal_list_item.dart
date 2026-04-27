import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/goal.dart';
import '../providers/goal_provider.dart';

class GoalListItem extends StatelessWidget {
  final Goal goal;

  const GoalListItem({super.key, required this.goal});

  void _showEditDialog(BuildContext context, GoalProvider goalProvider, String goalId) {
    final controller = TextEditingController(text: goal.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Edit Goal', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Goal title',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                goalProvider.editGoalTitle(goalId, controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalProvider = Provider.of<GoalProvider>(context);
    final goalId = goal.id;
    if (goalId == null) return const SizedBox.shrink();

    final isCompleted = goal.isCompleted;
    final isRunning = goal.isRunning;
    final isDeletable = goalProvider.canDelete(goal);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF00E676).withValues(alpha: 0.08)
                  : isRunning
                      ? const Color(0xFFD97736).withValues(alpha: 0.08)
                      : Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF00E676).withValues(alpha: 0.2)
                    : isRunning
                        ? const Color(0xFFD97736).withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Opacity(
              opacity: isCompleted ? 0.75 : 1.0,
              child: Row(
                children: [
                  // Completion toggle (only if not already completed)
                  GestureDetector(
                    onTap: isCompleted ? null : () => goalProvider.completeGoal(goalId),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCompleted
                              ? const Color(0x0000E676).withValues(
                                  red: 0, green: 0.9, blue: 0.46, alpha: 1)
                              : Colors.white.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                        color: isCompleted
                            ? const Color(0xFF00E676).withValues(alpha: 0.2)
                            : Colors.transparent,
                      ),
                      child: isCompleted
                          ? const Center(
                              child: Icon(Icons.check,
                                  size: 14, color: Color(0xFF00E676)),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Title + date tag (tap title to edit)
                  Expanded(
                    child: GestureDetector(
                      onTap: isCompleted ? null : () => _showEditDialog(context, goalProvider, goalId),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              decoration:
                                  isCompleted ? TextDecoration.lineThrough : null,
                              decorationColor: Colors.grey,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              DateFormat('MMM d, h:mm a')
                                  .format(goal.creationDate),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withValues(alpha: 0.4),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Timer display
                  Text(
                    goalProvider.formattedDuration(goal.elapsed),
                    style: const TextStyle(
                      fontFamily: 'SF Mono',
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Play button (only shown if not running and not completed)
                  if (!isCompleted && !isRunning) ...[
                    GestureDetector(
                      onTap: () => goalProvider.startTimer(goalId),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],

                  // Running indicator (pulsing dot when timer is running)
                  if (isRunning) ...[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFD97736).withValues(alpha: 0.2),
                        border: Border.all(
                          color: const Color(0xFFD97736).withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.timer,
                          size: 16,
                          color: Color(0xFFD97736),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],

                  // Delete button (only if never started)
                  if (isDeletable)
                    GestureDetector(
                      onTap: () => goalProvider.removeGoal(goalId),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
