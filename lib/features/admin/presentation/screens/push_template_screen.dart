import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/push_template_repository.dart';
import '../providers/live_scanner_providers.dart';

/// Returns copy to the regular announcement composer; this screen cannot send.
class PushTemplateScreen extends ConsumerWidget {
  const PushTemplateScreen({super.key, required this.activeDevices});
  final int? activeDevices;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('Administrator access required.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Push templates')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Private reusable notification drafts. Save or preview without sending. To send, open the existing announcement composer and confirm separately.',
          ),
          const SizedBox(height: 12),
          for (final slot in PushTemplateSlot.values)
            _TemplateTile(slot: slot, activeDevices: activeDevices),
        ],
      ),
    );
  }
}

class _TemplateTile extends ConsumerWidget {
  const _TemplateTile({required this.slot, required this.activeDevices});
  final PushTemplateSlot slot;
  final int? activeDevices;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pushTemplateProvider(slot));
    final record = verifiedOpsValue(state);
    return Card(
      color: AppColors.graphite,
      child: ListTile(
        title: Text(slot.label),
        subtitle: Text(
          record == null
              ? (state.hasError
                    ? 'Unavailable — check access'
                    : 'Awaiting server confirmation')
              : record.revision == 0
              ? 'Empty template'
              : 'Saved draft v${record.revision} · ${record.copy.title}',
        ),
        trailing: const Icon(Icons.edit_outlined),
        onTap: record == null
            ? null
            : () async {
                final copy = await Navigator.of(context).push<PushTemplateCopy>(
                  MaterialPageRoute(
                    builder: (_) => _TemplateEditor(
                      slot: slot,
                      record: record,
                      activeDevices: activeDevices,
                    ),
                  ),
                );
                if (copy != null &&
                    context.mounted &&
                    ref.read(isAdminProvider)) {
                  Navigator.of(context).pop(copy);
                }
              },
      ),
    );
  }
}

class _TemplateEditor extends ConsumerStatefulWidget {
  const _TemplateEditor({
    required this.slot,
    required this.record,
    required this.activeDevices,
  });
  final PushTemplateSlot slot;
  final PushTemplateRecord record;
  final int? activeDevices;
  @override
  ConsumerState<_TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends ConsumerState<_TemplateEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.record.copy.title);
    _body = TextEditingController(text: widget.record.copy.body);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  PushTemplateCopy get _copy =>
      PushTemplateCopy(_title.text.trim(), _body.text.trim());

  Future<void> _save() async {
    if (_busy || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    final copy = _copy;
    if (copy.error != null) {
      setState(() => _error = copy.error);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(pushTemplateRepositoryProvider)
          .save(widget.slot, widget.record.revision, copy, uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template saved. Nothing sent.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save. Check connection or reopen if another admin edited this template.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('Administrator access required.')),
      );
    }
    final copy = _copy;
    return Scaffold(
      appBar: AppBar(title: Text(widget.slot.label)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _title,
              enabled: !_busy,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Notification title',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            TextField(
              controller: _body,
              enabled: !_busy,
              maxLength: 200,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Notification message',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.warning)),
            const SizedBox(height: 12),
            const Text(
              'Notification preview',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            Card(
              color: AppColors.graphite,
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.gold,
                ),
                title: Text(copy.title.isEmpty ? 'Title' : copy.title),
                subtitle: Text(copy.body.isEmpty ? 'Message' : copy.body),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Audience if sent through the regular announcement composer: all active registered devices, filtered by user preferences.',
            ),
            Text(
              widget.activeDevices == null
                  ? 'Last loaded active-device count: unavailable'
                  : 'Last loaded active-device count: ${widget.activeDevices} (not a delivery guarantee).',
            ),
            const Text(
              'Force delivery is not stored in templates. Opening the composer never sends a notification.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _busy ? null : _save,
                  child: const Text('Save draft'),
                ),
                FilledButton(
                  onPressed: _busy || copy.error != null
                      ? null
                      : () => Navigator.pop(context, copy),
                  child: const Text('Use in composer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
