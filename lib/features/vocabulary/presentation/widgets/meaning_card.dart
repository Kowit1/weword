import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/meaning.dart';

/// Card displaying a single meaning with selection toggle.
///
/// When [showThaiInput] is true, shows a text field for the user
/// to enter the Thai meaning (since the dictionary API doesn't provide it).
class MeaningCard extends StatelessWidget {
  final Meaning meaning;
  final bool isSelected;
  final VoidCallback onToggle;
  final ValueChanged<String>? onThaiMeaningChanged;
  final bool showThaiInput;

  const MeaningCard({
    super.key,
    required this.meaning,
    required this.isSelected,
    required this.onToggle,
    this.onThaiMeaningChanged,
    this.showThaiInput = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withOpacity(0.1)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: part of speech + checkbox
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _posColor(meaning.partOfSpeech).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      meaning.partOfSpeech,
                      style: TextStyle(
                        color: _posColor(meaning.partOfSpeech),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondaryDark,
                      key: ValueKey(isSelected),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // English definition
              Text(
                meaning.englishDefinition,
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              // Thai meaning display or input
              if (meaning.thaiMeaning.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  meaning.thaiMeaning,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              // Thai meaning text field (for adding new words)
              if (showThaiInput && isSelected) ...[
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Enter Thai meaning (ความหมายภาษาไทย)',
                    hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 14),
                  onChanged: onThaiMeaningChanged,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Return a color based on part of speech for visual differentiation.
  Color _posColor(String pos) {
    switch (pos.toLowerCase()) {
      case 'noun':
        return AppColors.primary;
      case 'verb':
        return AppColors.accent;
      case 'adjective':
        return AppColors.warning;
      case 'adverb':
        return AppColors.optionC;
      default:
        return AppColors.textSecondaryDark;
    }
  }
}
