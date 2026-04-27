import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/goal.dart';
import '../providers/goal_provider.dart';

class GoalListItem extends StatelessWidget {
  final Goal goal;

  const GoalListItem({super.key, required this.goal});

  void _showEditDialog(
      BuildContext context, GoalProvider goalProvider, String goalId) {
    final controller = TextEditingController(text: goal.title);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final hint = fg.withValues(alpha: 0.5);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor:
            isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text('Edit Goal', style: TextStyle(color: fg)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: fg),
          decoration: InputDecoration(
            hintText: 'Goal title',
            hintStyle: TextStyle(color: hint),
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final fgOnSurface = isDark ? Colors.white : Colors.black;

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
                      : fgOnSurface.withValues(alpha: isDark ? 0.03 : 0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF00E676).withValues(alpha: 0.2)
                    : isRunning
                        ? const Color(0xFFD97736).withValues(alpha: 0.2)
                        : fgOnSurface.withValues(alpha: isDark ? 0.05 : 0.08),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Opacity(
              opacity: isCompleted ? 0.75 : 1.0,
              child: Row(
                children: [
                  // Completion toggle (only if not already completed)
                  GestureDetector(
                    onTap: isCompleted
                        ? null
                        : () => goalProvider.completeGoal(goalId),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCompleted
                              ? const Color(0xFF00E676)
                              : fg.withValues(alpha: 0.3),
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
                      onTap: isCompleted
                          ? null
                          : () => _showEditDialog(context, goalProvider, goalId),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: fg,
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: fg.withValues(alpha: 0.5),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: fgOnSurface.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              DateFormat('MMM d, h:mm a')
                                  .format(goal.creationDate),
                              style: TextStyle(
                                fontSize: 10,
                                color: fg.withValues(alpha: 0.5),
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
                    style: TextStyle(
                      fontFamily: 'SF Mono',
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: fg,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Play button (only if never started and not completed)
                  if (!isCompleted && !isRunning) ...[
                    GestureDetector(
                      onTap: () => goalProvider.startTimer(goalId),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: fgOnSurface.withValues(alpha: 0.08),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          size: 16,
                          color: fg.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],

                  // Running indicator (timer icon when active)
                  if (isRunning) ...[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFD97736).withValues(alpha: 0.2),
                        border: Border.all(
                          color:
                              const Color(0xFFD97736).withValues(alpha: 0.3),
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
                          color: fg.withValues(alpha: 0.4),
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
