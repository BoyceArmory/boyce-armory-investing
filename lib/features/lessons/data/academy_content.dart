import 'dart:convert';
import 'dart:typed_data';

import 'lesson_content.dart';
import 'lesson_models.dart';
import 'lesson_quizzes.dart';

const academyDrafts = 'academy_drafts';
const academyPublications = 'academy_lessons';
const academyImages = 'academy_images';
const academyMaxImageBytes = 300000;

class AcademyEntry {
  const AcademyEntry({
    required this.id,
    required this.sectionId,
    required this.lesson,
    required this.quiz,
    this.imageBase64 = '',
    this.hasImage = false,
    this.useBundledImage = false,
    this.hidden = false,
    this.isDraft = false,
    this.revision = 0,
  });

  final String id;
  final String sectionId;
  final LearnLesson lesson;
  final List<LessonQuizQuestion> quiz;
  final String imageBase64;
  final bool hasImage;
  final bool useBundledImage;
  final bool hidden;
  final bool isDraft;
  final int revision;

  static AcademyEntry bundled(LearnSection section, LearnLesson lesson) =>
      AcademyEntry(
        id: lesson.id,
        sectionId: section.id,
        lesson: lesson,
        quiz: lessonQuizzes[lesson.id] ?? const [],
        useBundledImage: lesson.imageAssetPath != null,
      );

  static AcademyEntry? bundledById(String id) {
    for (final section in learnSections) {
      final lesson = section.lessonById(id);
      if (lesson != null) return bundled(section, lesson);
    }
    return null;
  }

  static AcademyEntry? parse(String id, Map<String, dynamic> json) {
    final section = json['sectionId'];
    if (section is! String || !learnSections.any((s) => s.id == section)) {
      return null;
    }
    final existing = bundledById(id);
    if (existing != null && existing.sectionId != section) return null;
    final revision = json['revision'];
    if (revision is! int || revision < 1) return null;
    if (json['status'] == 'hidden') {
      return AcademyEntry(
        id: id,
        sectionId: section,
        lesson: LearnLesson(id: id, title: '', summary: '', bullets: const []),
        quiz: const [],
        hidden: true,
        revision: revision,
      );
    }
    if (json['status'] != 'published' && json['status'] != 'draft') return null;
    final title = json['title'];
    final summary = json['summary'];
    final bullets = json['bullets'];
    final body = json['body'];
    final featured = json['featured'];
    final quizRaw = json['quiz'];
    final hasImage = json['hasImage'];
    final bundledImage = json['useBundledImage'];
    final imageTitle = json['imageTitle'];
    final image = json['imageBase64'] ?? '';
    if (title is! String ||
        summary is! String ||
        body is! String ||
        featured is! bool ||
        bullets is! List ||
        bullets.any((v) => v is! String) ||
        quizRaw is! List ||
        hasImage is! bool ||
        bundledImage is! bool ||
        imageTitle is! String ||
        image is! String) {
      return null;
    }
    final quiz = <LessonQuizQuestion>[];
    for (final q in quizRaw) {
      if (q is! Map ||
          q['prompt'] is! String ||
          q['explanation'] is! String ||
          q['correctIndex'] is! int ||
          q['options'] is! List ||
          (q['options'] as List).any((v) => v is! String)) {
        return null;
      }
      quiz.add(
        LessonQuizQuestion(
          prompt: q['prompt'] as String,
          options: List<String>.from(q['options'] as List),
          correctIndex: q['correctIndex'] as int,
          explanation: q['explanation'] as String,
        ),
      );
    }
    final entry = AcademyEntry(
      id: id,
      sectionId: section,
      lesson: LearnLesson(
        id: id,
        title: title,
        summary: summary,
        bullets: List<String>.from(bullets),
        body: body,
        featured: featured,
        imageAssetPath: bundledImage ? existing?.lesson.imageAssetPath : null,
        imageTitle: imageTitle,
        cloudImage: hasImage,
        cloudQuiz: quiz,
      ),
      quiz: quiz,
      hasImage: hasImage,
      useBundledImage: bundledImage,
      imageBase64: image,
      isDraft: json['status'] == 'draft',
      revision: revision,
    );
    if (entry.validationError != null) return null;
    if (json['status'] == 'draft' &&
        hasImage &&
        decodeAcademyImage(image) == null) {
      return null;
    }
    return entry;
  }

  String? get validationError {
    bool text(String v, int max, {bool required = false}) =>
        v.length <= max && (!required || v.trim().isNotEmpty);
    if (!learnSections.any((s) => s.id == sectionId)) {
      return 'Choose a learning path.';
    }
    if (!text(lesson.title, 120, required: true) ||
        !text(lesson.summary, 500, required: true)) {
      return 'Enter a title (120 characters) and summary (500 characters).';
    }
    if (lesson.bullets.isEmpty ||
        lesson.bullets.length > 12 ||
        lesson.bullets.any((v) => !text(v, 600, required: true))) {
      return 'Enter 1–12 key points, up to 600 characters each.';
    }
    if (!text(lesson.body ?? '', 12000) ||
        !text(lesson.imageTitle ?? '', 120)) {
      return 'Detailed notes or image caption are too long.';
    }
    if (hasImage && useBundledImage) return 'Select only one image.';
    if (useBundledImage && bundledById(id)?.lesson.imageAssetPath == null) {
      return 'Bundled image is unavailable.';
    }
    if (quiz.isNotEmpty && quiz.length != 3) {
      return 'Use exactly three quiz questions, or no quiz.';
    }
    for (final q in quiz) {
      if (!text(q.prompt, 500, required: true) ||
          !text(q.explanation, 600, required: true) ||
          q.options.length != 3 ||
          q.options.any((v) => !text(v, 250, required: true)) ||
          q.correctIndex < 0 ||
          q.correctIndex > 2) {
        return 'Complete each enabled quiz question, three answers and explanation.';
      }
    }
    return null;
  }

  Map<String, dynamic> contentMap(String status, int nextRevision) => {
    'status': status,
    'sectionId': sectionId,
    'revision': nextRevision,
    'title': lesson.title,
    'summary': lesson.summary,
    'bullets': lesson.bullets,
    'body': lesson.body ?? '',
    'featured': lesson.featured,
    'quiz': [
      for (final q in quiz)
        {
          'prompt': q.prompt,
          'options': q.options,
          'correctIndex': q.correctIndex,
          'explanation': q.explanation,
        },
    ],
    'hasImage': hasImage,
    'useBundledImage': useBundledImage,
    'imageTitle': lesson.imageTitle ?? '',
  };
}

Uint8List? decodeAcademyImage(String value) {
  if (value.isEmpty || value.length > 400000) return null;
  try {
    final bytes = base64Decode(value);
    if (bytes.isEmpty || bytes.length > academyMaxImageBytes) return null;
    return bytes;
  } catch (_) {
    return null;
  }
}

/// Merge only published records (never drafts). Tombstones remove a bundled
/// lesson while retaining its durable completion ID for possible republishing.
List<LearnSection> mergeAcademyCatalog(List<AcademyEntry> entries) {
  final published = entries.where((entry) => !entry.isDraft).toList();
  final byId = {for (final entry in published) entry.id: entry};
  return [
    for (final section in learnSections)
      LearnSection(
        id: section.id,
        title: section.title,
        subtitle: section.subtitle,
        track: section.track,
        lessons: [
          for (final lesson in section.lessons)
            if (byId[lesson.id]?.hidden != true)
              byId[lesson.id]?.lesson ?? lesson,
          ...published
              .where(
                (e) =>
                    !e.hidden &&
                    e.sectionId == section.id &&
                    AcademyEntry.bundledById(e.id) == null,
              )
              .map((e) => e.lesson),
        ],
      ),
  ];
}
