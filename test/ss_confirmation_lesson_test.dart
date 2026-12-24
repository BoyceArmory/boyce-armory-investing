import 'package:boyce_armory/core/routing/route_paths.dart';
import 'package:boyce_armory/features/lessons/data/lesson_content.dart';
import 'package:boyce_armory/features/lessons/data/lesson_quizzes.dart';
import 'package:boyce_armory/features/scanner/presentation/widgets/ss_grade_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final section = learnSections.singleWhere((s) => s.id == 'technicals');
  final lesson = section.lessonById('ss-six-confirmations')!;

  test('SS lesson covers all six real checklist labels in order', () {
    expect(lesson.featured, isTrue);
    expect(lesson.bullets.length, ssGates.length);
    for (final (index, label) in ssGates.values.indexed) {
      expect(
        lesson.bullets[index].toUpperCase(),
        startsWith(label.toUpperCase()),
      );
    }
    expect(lesson.body, contains('5/6'));
    expect(lesson.body, contains('NO SS'));
    expect(lesson.body, contains('ten minutes'));
    final quiz = lessonQuizzes[lesson.id]!;
    expect(quiz.length, 3);
    for (final question in quiz) {
      expect(
        question.correctIndex,
        inInclusiveRange(0, question.options.length - 1),
      );
      expect(question.explanation, isNotEmpty);
    }
  });

  testWidgets('SS lesson card opens the matching Learn route', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: SSConfirmationLessonCard()),
        ),
        GoRoute(
          path: RoutePaths.lessonsLesson,
          builder: (_, state) {
            expect(state.pathParameters['sectionId'], section.id);
            expect(state.pathParameters['lessonId'], lesson.id);
            return Scaffold(body: Text(lesson.title));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Learn: The Six Confirmations'), findsOneWidget);
    await tester.tap(find.text('Learn: The Six Confirmations'));
    await tester.pumpAndSettle();
    expect(find.text(lesson.title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
