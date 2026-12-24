import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/animations/fade_slide_in.dart';
import '../../../../shared/buttons/primary_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/premium_card.dart';
import '../../data/lesson_models.dart';
import '../../data/academy_repository.dart';
import '../../data/lesson_progress_service.dart';
import '../../data/lesson_quizzes.dart';
import '../providers/lesson_providers.dart';
import '../widgets/learn_pill.dart';
import '../widgets/track_style.dart';
import 'image_viewer_screen.dart';

class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({
    super.key,
    required this.sectionId,
    required this.lessonId,
  });

  final String sectionId;
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LessonLookup? lookup = ref.watch(
      learnLessonByIdsProvider(
        (sectionId: sectionId, lessonId: lessonId),
      ),
    );

    final completed = lookup == null
        ? false
        : ref.watch(isLessonCompletedProvider(lookup.lesson.id));
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      appBar: AppBar(
        title: Text(lookup?.section.title ?? 'Lesson'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(RoutePaths.lessonsSectionFor(sectionId)),
        ),
        actions: <Widget>[
          if (lookup != null)
            IconButton(
              tooltip:
                  completed ? 'Mark as unread' : 'Mark as read',
              icon: Icon(
                completed
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: completed ? AppColors.bullish : AppColors.gold,
              ),
              onPressed: () async {
                final user = ref.read(currentFirebaseUserProvider);
                if (user == null) return;
                final svc = ref.read(lessonProgressServiceProvider);
                if (completed) {
                  await svc.markIncomplete(user.uid, lookup.lesson.id);
                } else {
                  await svc.markCompleted(user.uid, lookup.lesson.id);
                }
              },
            ),
        ],
      ),
      body: lookup == null
          ? const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'Lesson not found',
              message: 'This lesson may have been moved or removed.',
            )
          : _Body(section: lookup.section, lesson: lookup.lesson),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.section, required this.lesson});
  final LearnSection section;
  final LearnLesson lesson;

  String get _whyItMatters {
    if (lesson.id == 'ss-six-confirmations') {
      return 'The six checks combine market context, trend, momentum, participation, relative strength and breakout structure. A grade measures agreement, not certainty.';
    }
    final String t = lesson.title.toLowerCase();
    if (t.contains('risk')) {
      return 'Risk management keeps one bad trade from damaging your account.';
    }
    if (t.contains('rsi') || t.contains('macd')) {
      return 'Indicators help confirm momentum before entering a trade.';
    }
    if (t.contains('support') || t.contains('resistance')) {
      return 'Support and resistance help identify where price may react.';
    }
    if (t.contains('option') ||
        t.contains('call') ||
        t.contains('put')) {
      return 'Understanding options helps you follow alerts with confidence.';
    }
    if (t.contains('flag') || t.contains('setup')) {
      return 'Clean setups help you avoid random entries and trade with a plan.';
    }
    return 'This concept directly impacts entries, exits, and trade discipline.';
  }

  String get _howToUse => lesson.id == 'ss-six-confirmations'
      ? 'Read UP and DOWN separately. Look for all six checks on the same eligible five-minute candle and verify the read is fresh. Missing data or fewer than six checks means NO SS.'
      : 'Use this concept before entering a trade. Confirm the setup, check risk, '
          'understand the alert, and avoid chasing weak entries.';

  String get _keyTakeaway => lesson.id == 'ss-six-confirmations'
      ? '6/6 in one direction is an SS research signal, not a win probability or a trade recommendation.'
      : lesson.bullets.isNotEmpty
          ? lesson.bullets.first
          : 'Trade with a plan, manage risk, and stay disciplined.';

  @override
  Widget build(BuildContext context) {
    final TrackStyle ts = TrackStyle.forTrack(section.track);
    final Color accent = lesson.featured ? AppColors.gold : ts.color;
    final TextTheme tt = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        FadeSlideIn(
          child: PremiumCard(
            accent: lesson.featured
                ? PremiumCardAccent.gold
                : PremiumCardAccent.none,
            glow: lesson.featured,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (lesson.featured) ...<Widget>[
                  const LearnPill(
                    label: 'Featured lesson',
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 10),
                ],
                Text(lesson.title, style: tt.headlineSmall),
                const SizedBox(height: 8),
                Text(lesson.summary, style: tt.bodyLarge),
              ],
            ),
          ),
        ),
        if (lesson.cloudImage) ...<Widget>[
          const SizedBox(height: 16),
          _CloudLessonImage(lesson: lesson),
        ],
        if (!lesson.cloudImage && lesson.imageAssetPath != null &&
            lesson.imageAssetPath!.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: _LessonImageCard(lesson: lesson, accent: AppColors.info),
          ),
        ],
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 90),
          child: _InfoCard(
            title: 'Why this matters',
            content: _whyItMatters,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 130),
          child: _KeyPointsCard(bullets: lesson.bullets),
        ),
        if (lesson.body != null && lesson.body!.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          FadeSlideIn(
            delay: const Duration(milliseconds: 170),
            child: _InfoCard(
              title: 'Detailed notes',
              content: lesson.body!,
              color: AppColors.info,
            ),
          ),
        ],
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 210),
          child: _InfoCard(
            title: 'How to use this in a trade',
            content: _howToUse,
            color: AppColors.bullish,
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 250),
          child: _InfoCard(
            title: 'Key takeaway',
            content: _keyTakeaway,
            color: accent,
          ),
        ),
        const SizedBox(height: 22),
        FadeSlideIn(
          delay: const Duration(milliseconds: 280),
          child: _CompletionSection(lesson: lesson),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.content,
    required this.color,
  });
  final String title;
  final String content;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final TextTheme tt = Theme.of(context).textTheme;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(content, style: tt.bodyLarge),
        ],
      ),
    );
  }
}

class _KeyPointsCard extends StatelessWidget {
  const _KeyPointsCard({required this.bullets});
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    final TextTheme tt = Theme.of(context).textTheme;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'KEY POINTS',
            style: TextStyle(
              color: AppColors.bullish,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          if (bullets.isEmpty)
            Text('No key points yet.', style: tt.bodyMedium)
          else
            ...bullets.map(
              (String b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.bullish,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(b, style: tt.bodyLarge)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CloudLessonImage extends ConsumerWidget {
  const _CloudLessonImage({required this.lesson});
  final LearnLesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(academyImageProvider(lesson.id));
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if ((lesson.imageTitle ?? '').isNotEmpty)
            Text(lesson.imageTitle!, style: Theme.of(context).textTheme.titleMedium),
          image.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Image unavailable.'),
            data: (bytes) => bytes == null
                ? const Text('Image unavailable.')
                : GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(lesson.imageTitle ?? lesson.title)),
                        body: Center(child: InteractiveViewer(child: Image.memory(bytes))),
                      ),
                    )),
                    child: Image.memory(bytes, width: double.infinity, fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Text('Image unavailable.')),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LessonImageCard extends StatelessWidget {
  const _LessonImageCard({required this.lesson, required this.accent});
  final LearnLesson lesson;
  final Color accent;

  void _openFullscreen(BuildContext context) {
    final String path = lesson.imageAssetPath!;
    final String title = lesson.imageTitle?.trim().isNotEmpty == true
        ? lesson.imageTitle!
        : lesson.title;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImageViewerScreen(
          assetPath: path,
          heroTitle: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (lesson.imageTitle != null &&
              lesson.imageTitle!.trim().isNotEmpty) ...<Widget>[
            Text(
              lesson.imageTitle!,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
          ],
          // Tap anywhere on the image opens the fullscreen pinch-to-zoom +
          // save-to-photos viewer.
          GestureDetector(
            onTap: () => _openFullscreen(context),
            child: Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Hero(
                    tag: 'lesson_image_${lesson.imageAssetPath}',
                    child: Image.asset(
                      lesson.imageAssetPath!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (BuildContext c, _, __) => Container(
                        height: 140,
                        alignment: Alignment.center,
                        color: AppColors.carbon,
                        child: const Text(
                          'Image asset not bundled yet.',
                          style: TextStyle(color: AppColors.textTertiary),
                        ),
                      ),
                    ),
                  ),
                ),
                // Small "tap to expand" affordance bottom-right so users
                // know the image is interactive.
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.fullscreen,
                          size: 14,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tap to expand',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


/// End-of-lesson block. Lessons with a quiz are completed by passing it
/// (2 of 3 correct); lessons without one get a working MARK COMPLETE
/// button. Both write to `users/{uid}.completedLessons`.
class _CompletionSection extends ConsumerWidget {
  const _CompletionSection({required this.lesson});
  final LearnLesson lesson;

  Future<void> _markComplete(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentFirebaseUserProvider);
    if (user == null) {
      context.showSnack('Sign in to save your progress');
      return;
    }
    await ref
        .read(lessonProgressServiceProvider)
        .markCompleted(user.uid, lesson.id);
    await AnalyticsService.lessonCompleted(lesson.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool done = ref.watch(isLessonCompletedProvider(lesson.id));
    final List<LessonQuizQuestion>? quiz = lesson.cloudQuiz ?? lessonQuizzes[lesson.id];
    if (quiz == null || quiz.isEmpty) {
      return PrimaryButton(
        label: done ? 'COMPLETED' : 'MARK COMPLETE',
        icon: done ? Icons.check_circle : Icons.check_circle_outline,
        onPressed: done
            ? null
            : () async {
                await _markComplete(context, ref);
                if (context.mounted) {
                  context.showSnack('Lesson marked complete');
                }
              },
      );
    }
    return _QuizCard(
      key: ValueKey<Object>((lesson.id, Object.hashAll(quiz))),
      questions: quiz,
      alreadyDone: done,
      onPassed: () => _markComplete(context, ref),
    );
  }
}

class _QuizCard extends StatefulWidget {
  const _QuizCard({
    super.key,
    required this.questions,
    required this.alreadyDone,
    required this.onPassed,
  });
  final List<LessonQuizQuestion> questions;
  final bool alreadyDone;
  final Future<void> Function() onPassed;

  @override
  State<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<_QuizCard> {
  late List<int?> _picked;
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _picked = List<int?>.filled(widget.questions.length, null);
    _reported = false;
  }

  int get _answered => _picked.where((int? p) => p != null).length;
  int get _correct {
    int n = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      if (_picked[i] == widget.questions[i].correctIndex) n++;
    }
    return n;
  }

  int get _passMark => (widget.questions.length * 2 / 3).ceil();

  Future<void> _pick(int q, int option) async {
    if (_picked[q] != null) return;
    setState(() => _picked[q] = option);
    if (_answered == widget.questions.length &&
        _correct >= _passMark &&
        !_reported) {
      _reported = true;
      await widget.onPassed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme tt = Theme.of(context).textTheme;
    final bool finished = _answered == widget.questions.length;
    final bool passed = finished && _correct >= _passMark;
    return PremiumCard(
      accent: PremiumCardAccent.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.quiz_outlined, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'CHECK YOUR UNDERSTANDING',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (widget.alreadyDone)
                const LearnPill(label: 'Completed', color: AppColors.bullish),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Get $_passMark of ${widget.questions.length} right to complete '
            'this lesson.',
            style: tt.bodyMedium,
          ),
          for (int q = 0; q < widget.questions.length; q++) ...<Widget>[
            const SizedBox(height: 18),
            Text(
              '${q + 1}. ${widget.questions[q].prompt}',
              style: tt.titleSmall,
            ),
            const SizedBox(height: 10),
            for (int o = 0; o < widget.questions[q].options.length; o++)
              _OptionTile(
                text: widget.questions[q].options[o],
                state: _optionState(q, o),
                onTap: () => _pick(q, o),
              ),
            if (_picked[q] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  (_picked[q] == widget.questions[q].correctIndex
                          ? 'Correct. '
                          : 'Not quite. ') +
                      widget.questions[q].explanation,
                  style: tt.bodyMedium?.copyWith(
                    color: _picked[q] == widget.questions[q].correctIndex
                        ? AppColors.bullish
                        : AppColors.textSecondary,
                  ),
                ),
              ),
          ],
          if (finished) ...<Widget>[
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (passed ? AppColors.bullish : AppColors.bearish)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (passed ? AppColors.bullish : AppColors.bearish)
                      .withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    passed ? Icons.check_circle : Icons.refresh,
                    color: passed ? AppColors.bullish : AppColors.bearish,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      passed
                          ? '$_correct of ${widget.questions.length} - lesson complete'
                          : '$_correct of ${widget.questions.length} - review the lesson and try again',
                      style: tt.titleSmall,
                    ),
                  ),
                  if (!passed)
                    TextButton(
                      onPressed: () => setState(_reset),
                      child: const Text('RETRY'),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  _OptionState _optionState(int q, int o) {
    final int? p = _picked[q];
    if (p == null) return _OptionState.open;
    if (o == widget.questions[q].correctIndex) return _OptionState.correct;
    if (o == p) return _OptionState.wrong;
    return _OptionState.dimmed;
  }
}

enum _OptionState { open, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
  });
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color c = switch (state) {
      _OptionState.correct => AppColors.bullish,
      _OptionState.wrong => AppColors.bearish,
      _OptionState.dimmed => AppColors.textTertiary,
      _OptionState.open => AppColors.gold,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: state == _OptionState.open ? onTap : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.withValues(
                alpha: state == _OptionState.open ? 0.06 : 0.12,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: state == _OptionState.dimmed
                              ? AppColors.textTertiary
                              : null,
                        ),
                  ),
                ),
                if (state == _OptionState.correct)
                  const Icon(Icons.check, color: AppColors.bullish, size: 18),
                if (state == _OptionState.wrong)
                  const Icon(Icons.close, color: AppColors.bearish, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
