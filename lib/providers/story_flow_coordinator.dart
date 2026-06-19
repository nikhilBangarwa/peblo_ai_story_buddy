import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../domain/quiz_answer_result.dart';
import '../providers/error_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/story_data_provider.dart';
import '../providers/success_provider.dart';
import '../providers/tts_provider.dart';
import '../repositories/story_repository.dart';
import '../services/story_api_service.dart';

/// Wires providers together and coordinates the story → TTS → quiz → success flow.
class StoryFlowCoordinator {
  StoryFlowCoordinator._({
    required this.storyData,
    required this.tts,
    required this.quiz,
    required this.success,
    required this.error,
  });

  final StoryDataProvider storyData;
  final TtsProvider tts;
  final QuizProvider quiz;
  final SuccessProvider success;
  final ErrorProvider error;

  /// Creates all providers and binds cross-provider callbacks.
  static StoryFlowCoordinator create() {
    final errorProvider = ErrorProvider();
    final ttsProvider = TtsProvider(errorProvider: errorProvider);
    final quizProvider = QuizProvider();
    final successProvider = SuccessProvider();
    final storyDataProvider = StoryDataProvider(
      StoryRepository(MockStoryApiService()),
    );

    final coordinator = StoryFlowCoordinator._(
      storyData: storyDataProvider,
      tts: ttsProvider,
      quiz: quizProvider,
      success: successProvider,
      error: errorProvider,
    );

    ttsProvider.onCompleted = quizProvider.revealQuiz;

    // Side effects (haptics, confetti) live here — not in UI widgets.
    quizProvider.onAnswerEvaluated = coordinator._handleQuizAnswer;

    return coordinator;
  }

  void _handleQuizAnswer(QuizAnswerResult result) {
    switch (result.outcome) {
      case QuizAnswerOutcome.correct:
        HapticFeedback.lightImpact();
        success.celebrate();
      case QuizAnswerOutcome.wrong:
        HapticFeedback.mediumImpact();
        Future.delayed(const Duration(milliseconds: 1200), quiz.clearWrongAnswer);
      case QuizAnswerOutcome.alreadyAnswered:
      case QuizAnswerOutcome.noQuizLoaded:
        break;
    }
  }

  Future<void> initialize() async {
    await reloadStory();
  }

  Future<void> reloadStory() async {
    await storyData.loadStory();
    final story = storyData.story;
    if (story != null) {
      quiz.loadQuiz(story.quiz);
    }
  }

  Future<void> readStory() async {
    final story = storyData.story;
    if (story == null) return;

    quiz.reset();
    success.reset();
    await tts.readStory(story.content);
  }

  Future<void> resetSession() async {
    await tts.reset();
    quiz.reset();
    success.reset();
  }
}

/// Exposes [StoryFlowCoordinator] providers to the widget tree.
class StoryFlowScope extends StatefulWidget {
  const StoryFlowScope({super.key, required this.child});

  final Widget child;

  static StoryFlowCoordinator of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_InheritedStoryFlow>()!
        .coordinator;
  }

  @override
  State<StoryFlowScope> createState() => _StoryFlowScopeState();
}

class _StoryFlowScopeState extends State<StoryFlowScope> {
  late final StoryFlowCoordinator _coordinator;

  @override
  void initState() {
    super.initState();
    _coordinator = StoryFlowCoordinator.create();
    _coordinator.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _coordinator.error),
        ChangeNotifierProvider.value(value: _coordinator.storyData),
        ChangeNotifierProvider.value(value: _coordinator.tts),
        ChangeNotifierProvider.value(value: _coordinator.quiz),
        ChangeNotifierProvider.value(value: _coordinator.success),
      ],
      child: _InheritedStoryFlow(
        coordinator: _coordinator,
        child: widget.child,
      ),
    );
  }
}

class _InheritedStoryFlow extends InheritedWidget {
  const _InheritedStoryFlow({
    required this.coordinator,
    required super.child,
  });

  final StoryFlowCoordinator coordinator;

  @override
  bool updateShouldNotify(_InheritedStoryFlow oldWidget) => false;
}
