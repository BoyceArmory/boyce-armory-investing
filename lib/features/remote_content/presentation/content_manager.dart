import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/auth_state_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../data/remote_content.dart';
import '../../lessons/presentation/screens/lesson_manager_screen.dart';
import 'remote_content_card.dart';

class ContentManager extends ConsumerWidget {
  const ContentManager({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const Center(child: Text('Administrator access required.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Content manager',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Edit the five member-facing sections. Saving a draft does not publish it. Publishing changes app content only, never sends a push.',
        ),
        const SizedBox(height: 12),
        Card(
          color: AppColors.graphite,
          child: ListTile(
            leading: const Icon(Icons.school_outlined, color: AppColors.gold),
            title: const Text('Academy lessons'),
            subtitle: const Text('Create, preview, edit and publish lessons'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const LessonManagerScreen(),
            )),
          ),
        ),
        const SizedBox(height: 8),
        for (final slot in ContentSlot.values) _SlotTile(slot: slot),
      ],
    );
  }
}

class _SlotTile extends ConsumerWidget {
  const _SlotTile({required this.slot});
  final ContentSlot slot;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(remoteDraftProvider(slot));
    final l = ref.watch(remotePublishedProvider(slot));
    final draft = remoteVerified(d);
    final live = remoteVerified(l);
    final available = draft != null && live != null;
    return Card(
      color: AppColors.graphite,
      child: ListTile(
        title: Text(slot.label),
        subtitle: Text(
          !available
              ? (d.hasError || l.hasError
                    ? 'Unavailable — check access'
                    : 'Awaiting server confirmation')
              : '${live.published ? 'Published v${live.revision}' : 'Not visible'} · ${draft.revision == 0 ? 'No draft' : 'Draft v${draft.revision}'}',
        ),
        trailing: const Icon(Icons.edit_outlined, color: AppColors.gold),
        onTap: !available
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      _ContentEditor(slot: slot, draft: draft, live: live),
                ),
              ),
      ),
    );
  }
}

class _ContentEditor extends ConsumerStatefulWidget {
  const _ContentEditor({
    required this.slot,
    required this.draft,
    required this.live,
  });
  final ContentSlot slot;
  final ContentRecord draft;
  final ContentRecord live;
  @override
  ConsumerState<_ContentEditor> createState() => _ContentEditorState();
}

class _ContentEditorState extends ConsumerState<_ContentEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    final copy = widget.draft.copy ?? widget.live.copy;
    _title = TextEditingController(text: copy?.title ?? '');
    _body = TextEditingController(text: copy?.body ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  ContentCopy get copy => ContentCopy(_title.text.trim(), _body.text.trim());

  Future<void> _save(String action) async {
    if (_busy || !ref.read(isAdminProvider)) return;
    final uid = ref.read(currentFirebaseUserProvider)?.uid;
    if (uid == null) return;
    if (action != 'hide' && copy.validate(widget.slot) != null) {
      setState(() => _error = copy.validate(widget.slot));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (action != 'save') {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              action == 'publish'
                  ? 'Publish to members?'
                  : 'Hide published content?',
            ),
            content: Text(
              action == 'publish'
                  ? 'This replaces the visible ${widget.slot.label.toLowerCase()} for signed-in members. No notification will be sent.'
                  : 'This removes the visible content. Saved drafts and publication history are retained; unsaved changes are not saved.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(action == 'publish' ? 'Publish' : 'Hide'),
              ),
            ],
          ),
        );
        if (confirm != true || !mounted) return;
      }
      if (!ref.read(isAdminProvider) ||
          ref.read(currentFirebaseUserProvider)?.uid != uid) {
        return;
      }
      await ref
          .read(remoteContentRepositoryProvider)
          .change(
            widget.slot,
            uid,
            copy,
            draftRevision: widget.draft.revision,
            liveRevision: widget.live.revision,
            action: action,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action == 'save'
                  ? 'Draft saved'
                  : action == 'publish'
                  ? 'Published'
                  : 'Hidden',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not save. Check your connection and permissions, or reopen if another admin edited this slot.',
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
    final history = ref.watch(remoteHistoryProvider(widget.slot));
    final records = remoteVerified(history);
    return Scaffold(
      appBar: AppBar(title: Text(widget.slot.label)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _title,
              enabled: !_busy,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Title'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _body,
              enabled: !_busy,
              maxLength: widget.slot.maxBody,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(labelText: 'Message'),
              onChanged: (_) => setState(() {}),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.warning)),
            const SizedBox(height: 12),
            if (copy.validate(widget.slot) == null) ...[
              const Text(
                'Member preview',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              ContentPreview(slot: widget.slot, copy: copy),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _busy ? null : () => _save('save'),
                  child: const Text('Save draft'),
                ),
                FilledButton(
                  onPressed: _busy ? null : () => _save('publish'),
                  child: const Text('Publish'),
                ),
                if (widget.live.published)
                  TextButton(
                    onPressed: _busy ? null : () => _save('hide'),
                    child: const Text('Hide live'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Publication history (last 20)',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const Text(
              'Restore copies a previous version into the editor. Publish again to make it live.',
            ),
            if (records == null)
              Text(
                history.hasError
                    ? 'History unavailable'
                    : 'Awaiting server confirmation',
              ),
            if (records != null && records.isEmpty)
              const Text('No publications yet'),
            for (final record in records ?? <ContentRecord>[])
              ListTile(
                title: Text(
                  'v${record.revision} · ${record.published ? record.copy!.title : 'Hidden'}',
                ),
                subtitle: Text(
                  '${record.updatedAt == null ? 'Time unavailable' : DateFormat('MMM d, yyyy HH:mm').format(record.updatedAt!.toLocal())}'
                  '${record.actor == null ? '' : '\nAdmin: ${record.actor}'}',
                ),
                trailing: record.published
                    ? TextButton(
                        onPressed: _busy
                            ? null
                            : () {
                                setState(() {
                                  _title.text = record.copy!.title;
                                  _body.text = record.copy!.body;
                                  _error = null;
                                });
                              },
                        child: const Text('Restore'),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
