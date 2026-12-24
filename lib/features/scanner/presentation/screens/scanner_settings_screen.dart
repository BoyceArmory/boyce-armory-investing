import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../admin/presentation/providers/live_scanner_providers.dart';
import '../../data/scanner_settings_repository.dart';
import '../providers/outlook_providers.dart';
import '../widgets/ss_grade_panel.dart';

class ScannerSettingsScreen extends ConsumerWidget {
  const ScannerSettingsScreen({super.key});

  static void open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const ScannerSettingsScreen()),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('Administrator access required.')),
      );
    }
    final watch = ref.watch(opsConfigProvider('watchlist'));
    final live = ref.watch(opsConfigProvider('outlook'));
    final ss = ref.watch(opsConfigProvider('ss_grade'));
    final pushes = ref.watch(opsConfigProvider('ss_grade_notifications'));
    final watchConfig = verifiedOpsValue(watch);
    final visibility = verifiedOpsValue(live);
    final pilot = verifiedOpsValue(ss);
    final pref = verifiedOpsValue(pushes);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner settings'),
        actions: [
          IconButton(
            tooltip: 'Refresh settings',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(opsConfigProvider),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Day & Swing', style: Theme.of(context).textTheme.headlineSmall),
          const Text(
            'Shared production watchlist and premium access. SS is separate.',
          ),
          const SizedBox(height: 12),
          if (watchConfig == null)
            _status(
              'Watchlist',
              watch.hasError
                  ? 'Unavailable — check access'
                  : 'Awaiting server confirmation',
            )
          else
            _WatchlistEditor(
              key: ValueKey(watchConfig.toString()),
              config: watchConfig,
            ),
          if (visibility == null)
            _status(
              'Scanner access',
              live.hasError
                  ? 'Unavailable — check access'
                  : 'Awaiting server confirmation',
            )
          else
            _VisibilityEditor(
              key: ValueKey(visibility.toString()),
              config: visibility,
            ),
          const SizedBox(height: 12),
          Text(
            'SS day-only pilot',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          _status(
            'Preview',
            pilot == null
                ? 'Unverified'
                : pilot['visibility'] == 'admin'
                ? 'Admin only'
                : 'Not enabled',
          ),
          _status(
            'Research universe',
            '${ssSymbols.length} fixed pilot symbols',
          ),
          _status(
            'Private push preference',
            pref == null
                ? 'Unverified'
                : pref['enabled'] == true
                ? 'Opted in'
                : 'Off',
          ),
          const Text(
            'SS remains isolated and admin-only. No change to its universe, scoring or backend notification enablement here. Existing SS preference control remains on the SS tab.',
          ),
        ],
      ),
    );
  }

  static Widget _status(String title, String value) => Card(
    color: AppColors.graphite,
    child: ListTile(title: Text(title), subtitle: Text(value)),
  );
}

class _WatchlistEditor extends ConsumerStatefulWidget {
  const _WatchlistEditor({super.key, required this.config});
  final Map<String, dynamic> config;
  @override
  ConsumerState<_WatchlistEditor> createState() => _WatchlistEditorState();
}

class _WatchlistEditorState extends ConsumerState<_WatchlistEditor> {
  late final TextEditingController _ctrl;
  late final List<String> _before;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _before = scannerEditorSymbols(widget.config);
    _ctrl = TextEditingController(text: _before.join(', '));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    if (_busy || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    List<String> next;
    try {
      next = parseScannerWatchlist(_ctrl.text);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
      return;
    }
    final delta = WatchlistChange(_before, next);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Save production watchlist?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Explicit override: ${next.length} tickers'),
                Text(
                  'Added: ${delta.added.isEmpty ? 'None' : delta.added.join(', ')}',
                ),
                Text(
                  'Removed: ${delta.removed.isEmpty ? 'None' : delta.removed.join(', ')}',
                ),
                const SizedBox(height: 8),
                Text(next.join(', ')),
                const SizedBox(height: 8),
                const Text(
                  'This can change production watchlist policy for both Day and Swing. It does not create or delete TradingView alerts. New tickers need configured alerts; removing a ticker does not delete historical data.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm save'),
            ),
          ],
        ),
      );
      if (approved != true ||
          !mounted ||
          !ref.read(isAdminProvider) ||
          ref.read(currentFirebaseUserProvider)?.uid != uid) {
        return;
      }
      await ref
          .read(scannerSettingsRepositoryProvider)
          .saveWatchlist(widget.config, next, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Watchlist saved. Verify live feed coverage.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save. Check your connection or reload if settings changed elsewhere.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.graphite,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Production watchlist',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            scannerHasOverride(widget.config)
                ? '${_before.length} saved tickers'
                : 'No saved override. Showing app defaults; backend environment fallback may differ.',
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            enabled: !_busy,
            minLines: 3,
            maxLines: 6,
            maxLength: 700,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Tickers, comma or space separated',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppColors.warning)),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _ctrl.text = kDefaultWatchlist.join(', ');
                        _error = null;
                      }),
                child: const Text('Load app defaults'),
              ),
              FilledButton(
                onPressed: _busy ? null : _review,
                child: const Text('Review changes'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _VisibilityEditor extends ConsumerStatefulWidget {
  const _VisibilityEditor({super.key, required this.config});
  final Map<String, dynamic> config;
  @override
  ConsumerState<_VisibilityEditor> createState() => _VisibilityEditorState();
}

class _VisibilityEditorState extends ConsumerState<_VisibilityEditor> {
  bool _busy = false;
  Future<void> _change(String next) async {
    if (_busy || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final allowed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Change Day/Swing visibility?'),
          content: Text(
            next == 'all'
                ? 'Premium members and admins will be able to view Day and Swing scanner cards. Free users remain gated. SS stays admin-only.'
                : 'Day and Swing scanner cards will be visible only to admins. This does not change subscriptions, alert routing or SS.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
      if (allowed != true ||
          !mounted ||
          !ref.read(isAdminProvider) ||
          ref.read(currentFirebaseUserProvider)?.uid != uid) {
        return;
      }
      await ref
          .read(scannerSettingsRepositoryProvider)
          .saveVisibility(widget.config, next, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scanner visibility saved.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save; refresh settings and try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.config['visibility'] == 'all';
    return Card(
      color: AppColors.graphite,
      child: ListTile(
        title: const Text('Day/Swing access'),
        subtitle: Text(all ? 'Premium + admin' : 'Admin only'),
        trailing: TextButton(
          onPressed: _busy ? null : () => _change(all ? 'admin' : 'all'),
          child: Text(all ? 'Restrict' : 'Allow premium'),
        ),
      ),
    );
  }
}
