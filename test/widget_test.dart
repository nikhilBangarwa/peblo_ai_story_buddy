import 'package:flutter_test/flutter_test.dart';

import 'package:peblo_ai_story_buddy/main.dart';
import 'package:peblo_ai_story_buddy/models/quiz_model.dart';
import 'package:peblo_ai_story_buddy/models/story_model.dart';
import 'package:peblo_ai_story_buddy/repositories/quiz_repository.dart';
import 'package:peblo_ai_story_buddy/services/quiz_service.dart';
import 'package:peblo_ai_story_buddy/services/story_api_service.dart';

void main() {
  final quizRepository = QuizRepository();
  final quizService = QuizService();

  group('QuizRepository — JSON to QuizModel', () {
    test('loads quiz from backend JSON map', () {
      final quiz = quizRepository.loadFromJson({
        'question': 'What colour was Pip the Robot\'s lost gear?',
        'options': ['Red', 'Green', 'Blue', 'Yellow'],
        'answer': 'Blue',
      });

      expect(quiz.optionCount, 4);
      expect(quiz.question, isNotEmpty);
    });

    test('loads quiz nested inside story payload', () async {
      final payload = await MockStoryApiService(networkDelay: Duration.zero)
          .fetchStoryPayload();
      final quiz = quizRepository.loadFromStoryPayload(payload);

      expect(quiz.optionCount, 4);
      expect(quiz.options, isNot(contains(''))); // no hardcoded fallbacks
    });
  });

  group('QuizModel — dynamic option counts', () {
    test('supports 3 options without code changes', () {
      final quiz = QuizModel.fromJson({
        'question': 'Where did Pip lose his gear?',
        'options': ['Forest', 'City', 'Beach'],
        'answer': 'Forest',
      });

      expect(quiz.optionCount, 3);
    });

    test('supports 5 options from a future backend payload', () {
      final quiz = QuizModel.fromJson({
        'question': 'Pick Pip\'s favourite snack',
        'options': ['Bolts', 'Oil', 'Stars', 'Gears', 'Sparkles'],
        'answer': 'Sparkles',
      });

      expect(quiz.optionCount, 5);
    });

    test('supports 6+ options without UI changes', () {
      final quiz = QuizModel.fromJson({
        'question': 'Which path did Pip take?',
        'options': ['A', 'B', 'C', 'D', 'E', 'F'],
        'answer': 'C',
      });

      expect(quiz.optionCount, 6);
    });
  });

  group('QuizService — logic separated from UI', () {
    late QuizModel quiz;

    setUp(() {
      quiz = quizRepository.loadFromJson({
        'question': 'Test?',
        'options': ['A', 'B', 'C'],
        'answer': 'B',
      });
    });

    test('evaluates correct answer via model, not UI', () {
      final result = quizService.evaluate(
        quiz: quiz,
        selected: 'B',
        alreadyAnswered: false,
      );
      expect(result.isCorrect, isTrue);
    });

    test('evaluates wrong answer via model, not UI', () {
      final result = quizService.evaluate(
        quiz: quiz,
        selected: 'A',
        alreadyAnswered: false,
      );
      expect(result.isWrong, isTrue);
    });
  });

  group('StoryModel — API payload', () {
    test('parses full story with embedded quiz', () async {
      final payload = await MockStoryApiService(networkDelay: Duration.zero)
          .fetchStoryPayload();
      final quiz = quizRepository.loadFromStoryPayload(payload);
      final story = StoryModel.fromPayload(payload, quiz: quiz);

      expect(story.title, isNotEmpty);
      expect(story.content, contains('Pip'));
      expect(story.quiz.optionCount, 4);
    });
  });

  testWidgets('App loads story from API and shows read button', (tester) async {
    await tester.pumpWidget(const PebloStoryBuddyApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Read Me A Story'), findsOneWidget);
    expect(find.text('Peblo AI Story Buddy'), findsOneWidget);
  });
}
