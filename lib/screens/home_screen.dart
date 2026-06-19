import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/quiz_model.dart';
import '../models/story_model.dart';
import '../providers/error_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/story_data_provider.dart';
import '../providers/story_flow_coordinator.dart';
import '../providers/success_provider.dart';
import '../providers/tts_provider.dart';
import '../utils/app_constants.dart';
import '../utils/app_theme.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/quiz/quiz_card.dart';
import '../widgets/story_card.dart';
import '../widgets/success_card.dart';

/// Main screen — consumes API-driven [StoryModel] and coordinates providers.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _triggerConfetti() {
    _confettiController.play();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<SuccessProvider>().confettiFinished();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Selector<StoryDataProvider, StoryLoadState>(
                selector: (_, p) => p.loadState,
                builder: (context, loadState, _) {
                  if (loadState == StoryLoadState.loading) {
                    return const _StoryLoadingView();
                  }
                  if (loadState == StoryLoadState.error) {
                    return _StoryErrorView(
                      onRetry: () => StoryFlowScope.of(context).reloadStory(),
                    );
                  }
                  return _StoryLoadedView(onConfetti: _triggerConfetti);
                },
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: pi / 2,
                  maxBlastForce: 18,
                  minBlastForce: 8,
                  emissionFrequency: 0.04,
                  numberOfParticles: 24,
                  gravity: 0.15,
                  colors: const [
                    AppTheme.primaryPurple,
                    AppTheme.primaryPink,
                    AppTheme.primaryBlue,
                    AppTheme.primaryYellow,
                    AppTheme.successGreen,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryLoadedView extends StatelessWidget {
  const _StoryLoadedView({required this.onConfetti});

  final VoidCallback onConfetti;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              children: [
                const _HeaderSection(),
                const SizedBox(height: 20),
                Selector<SuccessProvider, bool>(
                  selector: (_, p) => p.isHappyBuddy,
                  builder: (_, isHappy, _) => BuddyWidget(isHappy: isHappy),
                ),
                const SizedBox(height: 20),
                Selector<StoryDataProvider, StoryModel?>(
                  selector: (_, p) => p.story,
                  builder: (_, story, _) {
                    if (story == null) return const SizedBox.shrink();
                    return StoryCard(story: story);
                  },
                ),
                const SizedBox(height: 24),
                const _ReadStoryButton(),
                const SizedBox(height: 8),
                const _ErrorBanner(),
                const SizedBox(height: 20),
                _QuizSection(onConfetti: onConfetti, onReset: () async {
                  await StoryFlowScope.of(context).resetSession();
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StoryLoadingView extends StatelessWidget {
  const _StoryLoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppTheme.primaryPurple),
          const SizedBox(height: 16),
          Text(
            'Loading your story...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _StoryErrorView extends StatelessWidget {
  const _StoryErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Selector<StoryDataProvider, String?>(
      selector: (_, p) => p.loadError,
      builder: (context, error, _) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off_rounded, size: 48, color: AppTheme.errorRed),
                const SizedBox(height: 16),
                Text(
                  error ?? 'Something went wrong.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try Again'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuizSection extends StatefulWidget {
  const _QuizSection({required this.onConfetti, required this.onReset});

  final VoidCallback onConfetti;
  final Future<void> Function() onReset;

  @override
  State<_QuizSection> createState() => _QuizSectionState();
}

class _QuizSectionState extends State<_QuizSection> {
  bool _confettiTriggered = false;

  @override
  Widget build(BuildContext context) {
    return Selector2<QuizProvider, SuccessProvider,
        ({bool showQuiz, bool showSuccess, bool confetti, QuizModel? quiz})>(
      selector: (_, quiz, success) => (
        showQuiz: quiz.isVisible && !quiz.isAnswered,
        showSuccess: success.isVisible,
        confetti: success.showConfetti,
        quiz: quiz.quiz,
      ),
      builder: (context, data, _) {
        if (data.confetti && !_confettiTriggered) {
          _confettiTriggered = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onConfetti();
          });
        }
        if (!data.confetti) _confettiTriggered = false;

        final story = context.read<StoryDataProvider>().story;

        if (data.showSuccess) {
          return SuccessCard(
            message: story?.successMessage,
            subtitle: story?.successSubtitle,
            onReadAgain: widget.onReset,
          );
        }

        if (data.showQuiz && data.quiz != null) {
          return QuizCard(key: const ValueKey('quiz-card'), quiz: data.quiz!);
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          AppConstants.appTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: -0.2, end: 0, duration: 500.ms),
        const SizedBox(height: 6),
        Text(
          AppConstants.appSubtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textDark.withValues(alpha: 0.65),
                fontSize: 15,
              ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
      ],
    );
  }
}

class _ReadStoryButton extends StatelessWidget {
  const _ReadStoryButton();

  @override
  Widget build(BuildContext context) {
    return Selector<TtsProvider, ({bool disabled, TtsState state})>(
      selector: (_, p) => (disabled: p.isButtonDisabled, state: p.state),
      builder: (context, data, _) {
        final isLoading = data.state == TtsState.loading;
        final isSpeaking = data.state == TtsState.speaking;

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: data.disabled
                ? null
                : () => StoryFlowScope.of(context).readStory(),
            icon: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  )
                : Icon(isSpeaking ? Icons.volume_up_rounded : Icons.menu_book_rounded),
            label: Text(
              isLoading
                  ? 'Getting Ready...'
                  : isSpeaking
                      ? 'Reading Story...'
                      : 'Read Me A Story',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryPurple,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.5),
              disabledForegroundColor: Colors.white70,
              minimumSize: const Size(double.infinity, 58),
              textStyle: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        )
            .animate()
            .fadeIn(delay: 300.ms, duration: 450.ms)
            .scale(
              begin: const Offset(0.92, 0.92),
              end: const Offset(1, 1),
              delay: 300.ms,
              duration: 450.ms,
              curve: Curves.easeOutBack,
            );
      },
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    return Selector<ErrorProvider, String?>(
      selector: (_, p) => p.hasError ? p.message : null,
      builder: (context, errorMessage, _) {
        if (errorMessage == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.errorRed.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.errorRed.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: AppTheme.errorRed),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  errorMessage,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.errorRed,
                        fontSize: 15,
                      ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).shake(hz: 3, duration: 350.ms);
      },
    );
  }
}
