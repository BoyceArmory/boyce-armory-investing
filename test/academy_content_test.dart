import 'package:boyce_armory/features/lessons/data/academy_content.dart';
import 'package:boyce_armory/features/lessons/data/lesson_content.dart';
import 'package:boyce_armory/features/lessons/data/lesson_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final original = AcademyEntry.bundledById('ss-six-confirmations')!;
  final newEntry = AcademyEntry(
    id: 'cloud-id',
    sectionId: 'technicals',
    lesson: const LearnLesson(
      id: 'cloud-id',
      title: 'New lesson',
      summary: 'Summary',
      bullets: ['Point'],
    ),
    quiz: const [],
  );

  test(
    'all bundled lessons are valid and preserve original completion IDs',
    () {
      final merged = mergeAcademyCatalog([]);
      final originalIds = learnSections
          .expand((s) => s.lessons)
          .map((l) => l.id)
          .toList();
      expect(merged.expand((s) => s.lessons).map((l) => l.id), originalIds);
      for (final section in learnSections) {
        for (final lesson in section.lessons) {
          expect(
            AcademyEntry.bundled(section, lesson).validationError,
            isNull,
            reason: lesson.id,
          );
        }
      }
    },
  );

  test('published revision replaces bundled content without changing ID', () {
    final pub = AcademyEntry.parse(original.id, {
      ...original.contentMap('published', 1),
      'title': 'Updated SS lesson',
    })!;
    final section = mergeAcademyCatalog([pub])
        .singleWhere((s) => s.id == 'technicals');
    expect(section.lessonById(original.id)?.title, 'Updated SS lesson');
    expect(section.lessonById(original.id)?.cloudQuiz?.length, 3);
  });

  test(
    'draft and unpublished quiz are never merged into the member catalog',
    () {
      final draft = AcademyEntry.parse(original.id, {
        ...original.contentMap('draft', 1),
        'title': 'Private',
        'imageBase64': '',
      })!;
      final newDraft = AcademyEntry.parse(newEntry.id, {
        ...newEntry.contentMap('draft', 1),
        'imageBase64': '',
      })!;
      final catalog = mergeAcademyCatalog([draft, newDraft]);
      final section = catalog.singleWhere((s) => s.id == 'technicals');
      expect(section.lessonById(original.id)?.title, original.lesson.title);
      expect(section.lessonById(newEntry.id), isNull);
    },
  );

  test(
    'new and hidden records merge without requiring static code changes',
    () {
      final pub = AcademyEntry.parse(
        newEntry.id,
        newEntry.contentMap('published', 1),
      )!;
      final hidden = AcademyEntry.parse(original.id, {
        'sectionId': original.sectionId,
        'revision': 2,
        'status': 'hidden',
      })!;
      final section = mergeAcademyCatalog([pub, hidden])
          .singleWhere((s) => s.id == 'technicals');
      expect(section.lessonById(original.id), isNull);
      expect(section.lessonById(newEntry.id)?.title, 'New lesson');
    },
  );

  test('reject malformed fields, invalid quiz, cross-section overwrite, oversized image', () {
    expect(
      AcademyEntry.parse(newEntry.id, {
        ...newEntry.contentMap('published', 1),
        'quiz': [{}],
      }),
      isNull,
    );
    expect(
      AcademyEntry.parse(original.id, {
        ...original.contentMap('published', 1),
        'sectionId': 'risk',
      }),
      isNull,
    );
    expect(
      AcademyEntry.parse(newEntry.id, {
        ...newEntry.contentMap('published', 1),
        'title': 12,
      }),
      isNull,
    );
    expect(decodeAcademyImage('x' * 400001), isNull);
    expect(decodeAcademyImage('not base64?'), isNull);
  });
}
