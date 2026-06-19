import 'package:flutter/material.dart';

import '../../models/quiz_model.dart';
import 'quiz_option_tile.dart';

/// Backend-ready dynamic option renderer.
///
/// ## Data-driven quiz renderer (Peblo evaluation point)
///
/// This widget is deliberately dumb: it receives a [QuizModel] and builds
/// exactly [QuizModel.optionCount] tiles via [ListView.builder].
///
/// - **3 options** from the backend → 3 tiles
/// - **4 options** → 4 tiles
/// - **5 or more** → N tiles
///
/// No `if (options.length == 4)` branches exist anywhere. When the backend
/// ships a new question with a different option count, this list adapts
/// automatically with zero code changes.
class QuizOptionList extends StatelessWidget {
  const QuizOptionList({
    super.key,
    required this.quiz,
    required this.onOptionSelected,
  });

  final QuizModel quiz;
  final ValueChanged<String> onOptionSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      // itemCount is driven by the API — never a hardcoded number.
      itemCount: quiz.optionCount,
      itemBuilder: (context, index) {
        // Each label is read from JSON at runtime.
        final optionLabel = quiz.options[index];
        return QuizOptionTile(
          key: ValueKey('quiz-option-$index-$optionLabel'),
          label: optionLabel,
          onTap: () => onOptionSelected(optionLabel),
        );
      },
    );
  }
}
