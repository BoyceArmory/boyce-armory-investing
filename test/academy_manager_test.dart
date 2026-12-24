import 'package:boyce_armory/core/providers/auth_state_provider.dart';
import 'package:boyce_armory/features/lessons/data/academy_content.dart';
import 'package:boyce_armory/features/lessons/data/academy_repository.dart';
import 'package:boyce_armory/features/lessons/presentation/screens/lesson_manager_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('manager blocks non-admins', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isAdminProvider.overrideWithValue(false)],
        child: const MaterialApp(home: LessonManagerScreen()),
      ),
    );
    expect(find.text('Administrator access required.'), findsOneWidget);
    expect(find.text('New lesson'), findsNothing);
  });

  testWidgets('admin opens bundled lesson editor without publishing', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isAdminProvider.overrideWithValue(true),
          academyDraftProvider.overrideWith(
            (ref) => Stream.value(<AcademyEntry>[]),
          ),
          academyPublishedProvider.overrideWith(
            (ref) => Stream.value(<AcademyEntry>[]),
          ),
        ],
        child: const MaterialApp(home: LessonManagerScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lesson Manager'), findsOneWidget);
    await tester.tap(find.text('How to Read a Boyce Armory Scanner Card'));
    await tester.pumpAndSettle();
    expect(find.text('Edit lesson'), findsOneWidget);
    expect(
      find.text('How to Read a Boyce Armory Scanner Card'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
