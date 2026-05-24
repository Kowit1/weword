import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Visual status of an answer option.
enum AnswerStatus { idle, correct, wrong, dimmed }

/// A single answer option card for the quiz game.
///
/// Shows a letter label (A/B/C/D) with the answer text.
/// Animates between idle, correct, wrong, and dimmed states.
class AnswerOptionCard extends StatelessWidget {
  final String label;
  final String text;
  final Color color;
  final AnswerStatus status;
  final VoidCallback? onTap;

  const AnswerOptionCard({
    super.key,
    required this.label,
    required this.text,
    required this.color,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = _backgroundColor();
    final borderColor = _borderColor();
    final textOpacity = status == AnswerStatus.dimmed ? 0.4 : 1.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: status == AnswerStatus.correct
                        ? AppColors.success
                        : status == AnswerStatus.wrong
                            ? AppColors.error
                            : color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: status == AnswerStatus.correct
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20)
                        : status == AnswerStatus.wrong
                            ? const Icon(Icons.close_rounded,
                                color: Colors.white, size: 20)
                            : Text(
                                label,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Opacity(
                    opacity: textOpacity,
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _backgroundColor() {
    switch (status) {
      case AnswerStatus.correct:
        return AppColors.success.withOpacity(0.1);
      case AnswerStatus.wrong:
        return AppColors.error.withOpacity(0.1);
      case AnswerStatus.dimmed:
        return Colors.transparent;
      case AnswerStatus.idle:
        return Colors.transparent;
    }
  }

  Color _borderColor() {
    switch (status) {
      case AnswerStatus.correct:
        return AppColors.success;
      case AnswerStatus.wrong:
        return AppColors.error;
      case AnswerStatus.dimmed:
        return Colors.grey.withOpacity(0.2);
      case AnswerStatus.idle:
        return Colors.grey.withOpacity(0.3);
    }
  }
}
