import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/academy_content.dart';
import '../../data/academy_repository.dart';
import '../../data/lesson_content.dart';
import '../../data/lesson_models.dart';

class LessonManagerScreen extends ConsumerStatefulWidget {
  const LessonManagerScreen({super.key});

  @override
  ConsumerState<LessonManagerScreen> createState() =>
      _LessonManagerScreenState();
}

class _LessonManagerScreenState extends ConsumerState<LessonManagerScreen> {
  String query = '';

  void _edit(AcademyEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _LessonEditor(entry: entry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('Administrator access required.')),
      );
    }
    final drafts = ref.watch(academyDraftProvider);
    final live = ref.watch(academyPublishedProvider);
    final draftMap = {
      for (final e in drafts.asData?.value ?? <AcademyEntry>[]) e.id: e,
    };
    final liveMap = {
      for (final e in live.asData?.value ?? <AcademyEntry>[]) e.id: e,
    };
    final all = <String, AcademyEntry>{
      for (final section in learnSections)
        for (final lesson in section.lessons)
          lesson.id: AcademyEntry.bundled(section, lesson),
      for (final entry in liveMap.values)
        if (!entry.hidden) entry.id: entry,
      ...draftMap,
    };
    final entries = all.values
        .where(
          (e) => e.lesson.title.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    final ready =
        drafts.hasValue && live.hasValue && !drafts.hasError && !live.hasError;
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson Manager')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: ready
            ? () {
                final id = ref.read(academyRepositoryProvider).newId();
                _edit(
                  AcademyEntry(
                    id: id,
                    sectionId: learnSections.first.id,
                    lesson: LearnLesson(
                      id: id,
                      title: '',
                      summary: '',
                      bullets: const [],
                    ),
                    quiz: const [],
                  ),
                );
              }
            : null,
        icon: const Icon(Icons.add),
        label: const Text('New lesson'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const Text(
            'Draft privately, preview, then publish to Academy members.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          if (!ready) ...[
            const SizedBox(height: 12),
            Text(
              drafts.hasError || live.hasError
                  ? 'Cloud lesson access is unavailable. Refresh after rules are deployed.'
                  : 'Loading latest lesson records…',
              style: const TextStyle(color: AppColors.warning),
            ),
            TextButton(
              onPressed: () {
                ref.invalidate(academyDraftProvider);
                ref.invalidate(academyPublishedProvider);
              },
              child: const Text('Refresh'),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Search lessons',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          for (final e in entries)
            Card(
              child: ListTile(
                title: Text(e.lesson.title),
                subtitle: Text(
                  '${learnSections.firstWhere((s) => s.id == e.sectionId).title} • '
                  '${liveMap[e.id]?.hidden == true
                      ? 'Hidden'
                      : liveMap[e.id] != null || AcademyEntry.bundledById(e.id) != null
                      ? 'Published'
                      : 'Draft only'}'
                  '${draftMap[e.id] != null && draftMap[e.id]!.revision != liveMap[e.id]?.revision ? ' • Unpublished draft' : ''}',
                ),
                trailing: const Icon(Icons.edit_outlined),
                enabled: ready,
                onTap: ready ? () => _edit(e) : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionFields {
  _QuestionFields(LessonQuizQuestion? q)
    : prompt = TextEditingController(text: q?.prompt ?? ''),
      options = List.generate(
        3,
        (i) => TextEditingController(
          text: q != null && i < q.options.length ? q.options[i] : '',
        ),
      ),
      explanation = TextEditingController(text: q?.explanation ?? ''),
      correct = q?.correctIndex ?? 0;
  final TextEditingController prompt;
  final List<TextEditingController> options;
  final TextEditingController explanation;
  int correct;

  LessonQuizQuestion get value => LessonQuizQuestion(
    prompt: prompt.text.trim(),
    options: options.map((c) => c.text.trim()).toList(),
    correctIndex: correct,
    explanation: explanation.text.trim(),
  );

  void dispose() {
    prompt.dispose();
    for (final option in options) {
      option.dispose();
    }
    explanation.dispose();
  }
}

class _LessonEditor extends ConsumerStatefulWidget {
  const _LessonEditor({required this.entry});
  final AcademyEntry entry;

  @override
  ConsumerState<_LessonEditor> createState() => _LessonEditorState();
}

class _LessonEditorState extends ConsumerState<_LessonEditor> {
  late String sectionId = widget.entry.sectionId;
  late final title = TextEditingController(text: widget.entry.lesson.title);
  late final summary = TextEditingController(text: widget.entry.lesson.summary);
  late final points = TextEditingController(
    text: widget.entry.lesson.bullets.join('\n'),
  );
  late final body = TextEditingController(text: widget.entry.lesson.body ?? '');
  late final caption = TextEditingController(
    text: widget.entry.lesson.imageTitle ?? '',
  );
  late bool featured = widget.entry.lesson.featured;
  late bool quizEnabled = widget.entry.quiz.isNotEmpty;
  late bool bundled = widget.entry.useBundledImage;
  late String imageBase64 = widget.entry.imageBase64;
  late final questions = List.generate(
    3,
    (i) => _QuestionFields(
      i < widget.entry.quiz.length ? widget.entry.quiz[i] : null,
    ),
  );
  bool busy = false;

  AcademyEntry get current => AcademyEntry(
    id: widget.entry.id,
    sectionId: sectionId,
    revision: widget.entry.revision,
    lesson: LearnLesson(
      id: widget.entry.id,
      title: title.text.trim(),
      summary: summary.text.trim(),
      bullets: points.text
          .split('\n')
          .map((v) => v.trim())
          .where((v) => v.isNotEmpty)
          .toList(),
      body: body.text.trim(),
      featured: featured,
      imageTitle: caption.text.trim(),
      imageAssetPath: bundled
          ? AcademyEntry.bundledById(widget.entry.id)?.lesson.imageAssetPath
          : null,
    ),
    quiz: quizEnabled ? questions.map((q) => q.value).toList() : const [],
    useBundledImage: bundled,
    imageBase64: imageBase64,
    hasImage: imageBase64.isNotEmpty,
  );

  @override
  void dispose() {
    for (final c in [title, summary, points, body, caption]) {
      c.dispose();
    }
    for (final q in questions) {
      q.dispose();
    }
    super.dispose();
  }

  void _message(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _chooseImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 65,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > academyMaxImageBytes || bytes.isEmpty) {
        _message('Choose a smaller image (300 KB maximum after compression).');
        return;
      }
      setState(() {
        imageBase64 = base64Encode(bytes);
        bundled = false;
      });
    } catch (_) {
      if (mounted) _message('Could not select image.');
    }
  }

  Future<bool> _confirm(String action, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(action),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save({required bool publish}) async {
    if (busy || !ref.read(isAdminProvider)) return;
    final entry = current;
    final error = entry.validationError;
    if (error != null) {
      _message(error);
      return;
    }
    if (publish &&
        !await _confirm(
          'Publish lesson',
          'Make this lesson visible to Academy members now? Your existing published version will be replaced.',
        )) {
      return;
    }
    if (!mounted || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    setState(() => busy = true);
    try {
      await ref
          .read(academyRepositoryProvider)
          .save(entry, uid, publish: publish);
      if (mounted) {
        _message(publish ? 'Lesson published.' : 'Private draft saved.');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        _message('Could not save. Check your connection or reopen the lesson.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _hide() async {
    if (busy || !ref.read(isAdminProvider)) return;
    // Hide the saved lesson, not unsaved editor text.
    if (!await _confirm(
      'Hide lesson',
      'Remove this lesson from the member catalog? The saved draft and completion records are preserved.',
    )) {
      return;
    }
    if (!mounted || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    setState(() => busy = true);
    try {
      await ref.read(academyRepositoryProvider).hide(widget.entry, uid);
      if (mounted) {
        _message('Lesson hidden.');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) _message('Could not hide. Reopen the lesson and retry.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _preview() {
    final e = current;
    final bytes = decodeAcademyImage(e.imageBase64);
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(e.lesson.title.isEmpty ? 'Untitled draft' : e.lesson.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.lesson.summary),
              if (bytes != null)
                Image.memory(
                  bytes,
                  errorBuilder: (_, _, _) => const Text('Image unavailable.'),
                ),
              if (e.lesson.imageAssetPath != null)
                Image.asset(e.lesson.imageAssetPath!),
              for (final p in e.lesson.bullets)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('• $p'),
                ),
              const SizedBox(height: 12),
              Text(e.lesson.body ?? ''),
              for (final (index, q) in e.quiz.indexed) ...[
                const SizedBox(height: 12),
                Text(
                  '${index + 1}. ${q.prompt}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final (i, answer) in q.options.indexed)
                  Text('${i == q.correctIndex ? '✓' : '○'} $answer'),
                Text(q.explanation),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Close preview'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    int max, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: c,
      maxLength: max,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('Administrator access required.')),
      );
    }
    final hasExisting =
        widget.entry.revision > 0 ||
        AcademyEntry.bundledById(widget.entry.id) != null;
    final bytes = decodeAcademyImage(imageBase64);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit lesson')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          DropdownButtonFormField<String>(
            initialValue: sectionId,
            decoration: const InputDecoration(labelText: 'Learning path'),
            items: [
              for (final s in learnSections)
                DropdownMenuItem(value: s.id, child: Text(s.title)),
            ],
            onChanged: hasExisting || busy
                ? null
                : (v) => setState(() => sectionId = v!),
          ),
          const SizedBox(height: 16),
          _field(title, 'Title', 120),
          _field(summary, 'Summary', 500, lines: 2),
          _field(points, 'Key points — one per line', 7200, lines: 4),
          _field(body, 'Detailed notes', 12000, lines: 5),
          SwitchListTile(
            title: const Text('Featured lesson'),
            value: featured,
            onChanged: busy ? null : (v) => setState(() => featured = v),
          ),
          if (bytes != null)
            Image.memory(
              bytes,
              height: 180,
              errorBuilder: (_, _, _) => const Text('Image unavailable.'),
            ),
          if (bundled && widget.entry.lesson.imageAssetPath != null)
            Image.asset(widget.entry.lesson.imageAssetPath!, height: 180),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: busy ? null : _chooseImage,
                icon: const Icon(Icons.image_outlined),
                label: const Text('Choose graphic'),
              ),
              if (bytes != null || bundled)
                TextButton(
                  onPressed: busy
                      ? null
                      : () {
                          setState(() {
                            imageBase64 = '';
                            bundled = false;
                          });
                        },
                  child: const Text('Remove graphic'),
                ),
            ],
          ),
          _field(caption, 'Image caption (optional)', 120),
          SwitchListTile(
            title: const Text('Include three-question quiz'),
            value: quizEnabled,
            onChanged: busy ? null : (v) => setState(() => quizEnabled = v),
          ),
          if (quizEnabled)
            for (final (i, q) in questions.indexed) ...[
              const Divider(),
              Text(
                'Question ${i + 1}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _field(q.prompt, 'Question', 500, lines: 2),
              for (final (j, c) in q.options.indexed)
                _field(c, 'Answer ${j + 1}', 250),
              DropdownButtonFormField<int>(
                initialValue: q.correct,
                decoration: const InputDecoration(labelText: 'Correct answer'),
                items: [
                  for (var j = 0; j < 3; j++)
                    DropdownMenuItem(value: j, child: Text('Answer ${j + 1}')),
                ],
                onChanged: busy ? null : (v) => setState(() => q.correct = v!),
              ),
              const SizedBox(height: 12),
              _field(q.explanation, 'Explanation', 600, lines: 2),
            ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: busy ? null : _preview,
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Preview draft'),
          ),
          OutlinedButton(
            onPressed: busy ? null : () => _save(publish: false),
            child: const Text('Save private draft'),
          ),
          FilledButton(
            onPressed: busy ? null : () => _save(publish: true),
            child: const Text('Publish lesson'),
          ),
          if (hasExisting)
            TextButton(
              onPressed: busy ? null : _hide,
              child: const Text('Hide lesson'),
            ),
          if (busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
