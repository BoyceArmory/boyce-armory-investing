import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';

import '../models/direction_record_model.dart';
import '../theme/app_colors.dart';
import 'analytics_service.dart';

/// Dec 19 2026: small growth helpers. One-time flags live on the user doc
/// (users/{uid}.tourSeenAt, .reviewPromptAt, .inviteShares) so they follow
/// the account across devices.
class GrowthService {
  GrowthService._();

  static DocumentReference<Map<String, dynamic>>? _me() {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : FirebaseFirestore.instance.collection('users').doc(uid);
  }

  static bool _reviewCheckedThisSession = false;
  static bool _tourCheckedThisSession = false;

  /// Ask for an App Store / Play rating after a recent Hit (a happy moment),
  /// at most once every 120 days. The OS may still decide not to show it.
  static Future<void> maybeAskForReview(DeskDirection d) async {
    if (_reviewCheckedThisSession) return;
    final DeskCall? best = d.best;
    if (best == null || best.result != 'hit' || best.calledAt == null) return;
    if (DateTime.now().difference(best.calledAt!).inDays > 14) return;
    _reviewCheckedThisSession = true;
    final DocumentReference<Map<String, dynamic>>? me = _me();
    if (me == null) return;
    try {
      final DocumentSnapshot<Map<String, dynamic>> snap = await me.get();
      final DateTime? last = DateTime.tryParse((snap.data()?['reviewPromptAt'] ?? '').toString());
      if (last != null && DateTime.now().difference(last).inDays < 120) return;
      final InAppReview review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await review.requestReview();
      await me.set(<String, dynamic>{'reviewPromptAt': DateTime.now().toUtc().toIso8601String()}, SetOptions(merge: true));
      await AnalyticsService.reviewPromptShown();
    } catch (_) {
      // Best effort: never block the Home screen on a rating prompt.
    }
  }

  /// Share an invite and count it on the user doc.
  static Future<void> shareInvite(BuildContext context) async {
    final String code = (FirebaseAuth.instance.currentUser?.uid ?? '').padRight(6, 'X').substring(0, 6).toUpperCase();
    await SharePlus.instance.share(ShareParams(
      text: 'I use Boyce Armory for daily UP/DOWN direction calls on SPY, QQQ and big tech, '
          'with every call graded in public. Get it here: https://boycearmory.com/?ref=$code',
      subject: 'Boyce Armory',
    ));
    final DocumentReference<Map<String, dynamic>>? me = _me();
    if (me != null) {
      await me.set(<String, dynamic>{
        'inviteShares': FieldValue.increment(1),
        'inviteCode': code,
      }, SetOptions(merge: true));
    }
    await AnalyticsService.inviteShared();
  }

  /// Three-screen welcome tour, shown once per account on Home.
  static Future<void> maybeShowTour(BuildContext context) async {
    if (_tourCheckedThisSession) return;
    _tourCheckedThisSession = true;
    final DocumentReference<Map<String, dynamic>>? me = _me();
    if (me == null) return;
    try {
      final DocumentSnapshot<Map<String, dynamic>> snap = await me.get();
      if (snap.data()?['tourSeenAt'] != null) return;
      if (!context.mounted) return;
      final bool? finished = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.carbon,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (BuildContext c) => const _WelcomeTour(),
      );
      await me.set(<String, dynamic>{'tourSeenAt': DateTime.now().toUtc().toIso8601String()}, SetOptions(merge: true));
      await AnalyticsService.tourFinished(finished != true);
    } catch (_) {}
  }
}

class _WelcomeTour extends StatefulWidget {
  const _WelcomeTour();
  @override
  State<_WelcomeTour> createState() => _WelcomeTourState();
}

class _WelcomeTourState extends State<_WelcomeTour> {
  final PageController _pc = PageController();
  int _page = 0;

  static const List<(IconData, String, String)> _pages = <(IconData, String, String)>[
    (Icons.swap_vert, 'UP or DOWN, Day or Swing',
        'Every ticker on the Scanner has a card. Green bull means the trend is up, red bear means down. '
            'When a setup appears you get a direction call: UP or DOWN, for today or the next 10 trading days.'),
    (Icons.fact_check_outlined, 'Every call is graded',
        'Calls are graded Hit, Miss or Flat when their window ends, and every one stays in the Track Record, '
            'misses included. Compare a rule against its baseline before you trust it.'),
    (Icons.school_outlined, 'Learn, then trade your plan',
        'Lessons with quick quizzes explain each setup, and the chat rooms are where traders compare notes. '
            'The calls are information, not financial advice. How you trade them is your decision.'),
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool last = _page == _pages.length - 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          SizedBox(
            height: 300,
            child: PageView(
              controller: _pc,
              onPageChanged: (int i) => setState(() => _page = i),
              children: <Widget>[
                for (final (IconData icon, String title, String body) in _pages)
                  Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                    Icon(icon, color: AppColors.gold, size: 56),
                    const SizedBox(height: 18),
                    Text(title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Text(body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.4)),
                  ]),
              ],
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
            for (int i = 0; i < _pages.length; i++)
              Container(
                width: i == _page ? 22 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.gold : AppColors.textTertiary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ]),
          const SizedBox(height: 18),
          Row(children: <Widget>[
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('SKIP')),
            const Spacer(),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.obsidian),
              onPressed: () => last
                  ? Navigator.pop(context, true)
                  : _pc.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
              child: Text(last ? 'GET STARTED' : 'NEXT'),
            ),
          ]),
        ]),
      ),
    );
  }
}
