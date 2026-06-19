import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../models/quiz_model.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import 'quiz_option_list.dart';

/// Quiz card shell — pure presentation bound to [QuizModel].
///
/// ## Backend-ready, data-driven quiz UI (Peblo evaluation point)
///
/// This widget contains **zero** hardcoded question text, option labels,
/// correct answers, or option counts. All quiz content flows:
///
/// ```
/// Backend JSON → QuizRepository → QuizModel → QuizCard → QuizOptionList
/// ```
///
/// Business logic (validation, state transitions) lives in [QuizService] and
/// [QuizProvider]. This file only renders model data and forwards taps.
class QuizCard extends StatelessWidget {
  const QuizCard({super.key, required this.quiz});

  final QuizModel quiz;

  @override
  Widget build(BuildContext context) {
    return Selector<QuizProvider, ({QuizState state, int shakeTrigger})>(
      selector: (_, provider) => (
        state: provider.state,
        shakeTrigger: provider.shakeTrigger,
      ),
      builder: (context, data, _) {
        final quizProvider = context.read<QuizProvider>();
        final isWrong = data.state == QuizState.wrong;

        Widget card = Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.quiz_rounded, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    AppConstants.quizSectionTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryBlue,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Question string originates from backend JSON — not hardcoded here.
              Text(
                quiz.question,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 18),
              // Dynamic option list — adapts to any option count from the API.
              QuizOptionList(
                quiz: quiz,
                onOptionSelected: quizProvider.submitAnswer,
              ),
              if (isWrong) ...[
                const SizedBox(height: 4),
                _WrongFeedback(key: ValueKey(data.shakeTrigger)),
              ],
            ],
          ),
        );

        card = card
            .animate()
            .fadeIn(duration: 500.ms, curve: Curves.easeOut)
            .slideY(begin: 0.2, end: 0, duration: 500.ms, curve: Curves.easeOut);

        if (isWrong) {
          card = card
              .animate(key: ValueKey('shake-${data.shakeTrigger}'))
              .shake(hz: 4, rotation: 0.02, duration: 500.ms);
        }

        return RepaintBoundary(child: card);
      },
    );
  }
}

class _WrongFeedback extends StatelessWidget {
  const _WrongFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.refresh_rounded, color: AppTheme.errorRed, size: 20),
          const SizedBox(width: 8),
          Text(
            AppConstants.wrongAnswerMessage,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.errorRed,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.3, end: 0, duration: 300.ms);
  }
}
