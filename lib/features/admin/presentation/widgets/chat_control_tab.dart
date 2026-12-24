import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers/auth_state_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../chat/data/chat_models.dart';
import '../../../chat/data/chat_rooms.dart';
import '../../../chat/presentation/providers/chat_providers.dart';

/// Moderation is enforced in Firestore, not just by hidden UI controls.
/// No changes are made until the administrator explicitly saves.
class ChatControlTab extends ConsumerWidget {
  const ChatControlTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isAdminProvider)) {
      return const Center(child: Text('Admin only'));
    }
    final config = ref.watch(chatRoomConfigProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Chat control center',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Text(
          'Manage community rooms, review reports and restrict posting. ADMIN BUYS remains Premium and admin-post-only.',
        ),
        const SizedBox(height: 16),
        const Text(
          'ROOM MANAGER',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        config.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => const Text(
            'Room settings unavailable. Check Firebase rules before editing.',
          ),
          data: (data) => Column(
            children: [
              for (final room in mergeChatRooms(data, includeHidden: true))
                ListTile(
                  title: Text(room.title),
                  subtitle: Text(
                    room.id == 'admin_buys'
                        ? 'Protected broadcast room'
                        : '${data[room.id]?['visible'] == false ? 'Hidden' : 'Visible'} · ${room.adminOnly ? 'Locked' : 'Open'}',
                  ),
                  trailing: room.id == 'admin_buys'
                      ? const Icon(Icons.lock_outline)
                      : IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _editRoom(context, ref, room, data[room.id]),
                        ),
                ),
              OutlinedButton.icon(
                onPressed: () => _editRoom(context, ref, null, null),
                icon: const Icon(Icons.add),
                label: const Text('Create room'),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        const Text(
          'REPORTED MESSAGES',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        _Reports(),
        const Divider(height: 32),
        const Text(
          'MEMBER MODERATION',
          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Posting restrictions affect chat only. Existing account membership is unchanged.',
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _restrict(context, ref),
          icon: const Icon(Icons.person_off_outlined),
          label: const Text('Restrict member by UID'),
        ),
        const _Restrictions(),
      ],
    );
  }
}

Future<bool> _confirm(BuildContext context, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Confirm change'),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;

void _feedback(BuildContext context, String message) {
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

Future<void> _editRoom(
  BuildContext context,
  WidgetRef ref,
  ChatRoomDef? room,
  Map<String, dynamic>? existing,
) async {
  final id = TextEditingController(text: room?.id ?? '');
  final title = TextEditingController(text: room?.title ?? '');
  final description = TextEditingController(text: room?.description ?? '');
  final order = TextEditingController(
    text:
        (existing?['order'] ??
                (room == null
                    ? 100
                    : chatRooms.indexWhere((r) => r.id == room.id) * 10))
            .toString(),
  );
  var visible = existing?['visible'] != false;
  var locked = room?.adminOnly ?? false;
  var images = room?.allowImages ?? true;
  final key = GlobalKey<FormState>();
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(room == null ? 'New room' : 'Edit room'),
        content: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: id,
                  readOnly: room != null,
                  decoration: const InputDecoration(
                    labelText: 'Stable room ID',
                  ),
                  validator: (v) =>
                      v == null ||
                          !RegExp(r'^[a-z][a-z0-9_-]{1,39}$').hasMatch(v) ||
                          v == 'admin_buys' ||
                          v.startsWith('call_')
                      ? 'Use 2–40 lowercase letters, numbers, _ or -'
                      : null,
                ),
                TextFormField(
                  controller: title,
                  maxLength: 60,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: description,
                  maxLength: 240,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextFormField(
                  controller: order,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Display order (1–999)',
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return n == null || n < 1 || n > 999 ? 'Enter 1–999' : null;
                  },
                ),
                SwitchListTile(
                  title: const Text('Visible to members'),
                  value: visible,
                  onChanged: (v) => setState(() => visible = v),
                ),
                SwitchListTile(
                  title: const Text('Admin posting only'),
                  value: locked,
                  onChanged: (v) => setState(() => locked = v),
                ),
                SwitchListTile(
                  title: const Text('Allow images'),
                  value: images,
                  onChanged: (v) => setState(() => images = v),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState?.validate() == true) Navigator.pop(c, true);
            },
            child: const Text('Review save'),
          ),
        ],
      ),
    ),
  );
  final roomId = id.text.trim(),
      name = title.text.trim(),
      summary = description.text.trim();
  final position = int.tryParse(order.text);
  id.dispose();
  title.dispose();
  description.dispose();
  order.dispose();
  if (result != true || position == null || !context.mounted) return;
  if (!await _confirm(
    context,
    'Save $name? ${visible ? 'Visible' : 'Hidden from members'}, ${locked ? 'admin posting only' : 'community posting'}, images ${images ? 'allowed' : 'disabled'}. Existing messages are retained.',
  )) {
    return;
  }
  if (!context.mounted) return;
  try {
    final uid = ref.read(currentFirebaseUserProvider)!.uid;
    final db = FirebaseFirestore.instance;
    final target = db.collection('chat_room_config').doc(roomId);
    await db.runTransaction((tx) async {
      final snap = await tx.get(target);
      if (room == null &&
          (snap.exists || chatRooms.any((r) => r.id == roomId))) {
        throw StateError('Room already exists; edit it instead.');
      }
      if (room != null &&
          (snap.exists != (existing != null) ||
              snap.data()?['updatedAt'] != existing?['updatedAt'])) {
        throw StateError('Room changed; reopen editor.');
      }
      tx.set(target, {
        'title': name,
        'description': summary,
        'order': position,
        'visible': visible,
        'locked': locked,
        'allowImages': images,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': uid,
      });
    });
    if (context.mounted) _feedback(context, 'Room settings saved');
  } catch (e) {
    if (context.mounted) _feedback(context, 'Save failed: $e');
  }
}

class _Reports extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chat_reports')
          .where('status', isEqualTo: 'open')
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Reports unavailable — deploy compatible rules first.',
          );
        }
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final docs = snapshot.data!.docs.toList()
          ..sort(
            (a, b) => (b.data()['createdAt'] ?? '').toString().compareTo(
              (a.data()['createdAt'] ?? '').toString(),
            ),
          );
        if (docs.isEmpty) return const Text('No open reports.');
        return Column(
          children: [
            const Text(
              'Up to 50 open reports. Review each report before taking action.',
            ),
            for (final doc in docs)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${doc.data()['reason']} · ${doc.data()['roomId']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Reported sender: ${doc.data()['senderName']}'),
                      Text(
                        (doc.data()['messageText'] ?? '').toString(),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text((doc.data()['createdAt'] ?? '').toString()),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => _resolve(context, ref, doc, false),
                            child: const Text('Dismiss'),
                          ),
                          TextButton(
                            onPressed: () => _resolve(context, ref, doc, true),
                            child: const Text('Remove message'),
                          ),
                          TextButton(
                            onPressed: () => _restrict(
                              context,
                              ref,
                              uid: doc.data()['senderId']?.toString(),
                            ),
                            child: const Text('Restrict sender'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

Future<void> _resolve(
  BuildContext context,
  WidgetRef ref,
  QueryDocumentSnapshot<Map<String, dynamic>> report,
  bool remove,
) async {
  if (!await _confirm(
    context,
    remove
        ? 'Hide the reported message and resolve this report? The report snapshot is retained.'
        : 'Dismiss this report without changing the message?',
  )) {
    return;
  }
  if (!context.mounted) return;
  try {
    final uid = ref.read(currentFirebaseUserProvider)!.uid;
    final db = FirebaseFirestore.instance;
    final data = report.data();
    final message = db
        .collection('chat_rooms')
        .doc(data['roomId'] as String)
        .collection('messages')
        .doc(data['messageId'] as String);
    await db.runTransaction((tx) async {
      final fresh = await tx.get(report.reference);
      if (fresh.data()?['status'] != 'open') {
        throw StateError('Report already handled.');
      }
      final msg = remove ? await tx.get(message) : null;
      if (remove && msg?.exists == true) {
        tx.update(message, {
          'deleted': true,
          'text': '',
          'imageUrl': '',
          'deletedBy': uid,
          'deletedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      tx.update(report.reference, {
        'status': remove ? 'resolved' : 'dismissed',
        'resolvedBy': uid,
        'resolvedAt': FieldValue.serverTimestamp(),
      });
    });
    if (context.mounted) _feedback(context, 'Report updated');
  } catch (e) {
    if (context.mounted) _feedback(context, 'Action failed: $e');
  }
}

Future<void> _restrict(
  BuildContext context,
  WidgetRef ref, {
  String? uid,
}) async {
  final member = TextEditingController(text: uid ?? '');
  final reason = TextEditingController();
  var hours = 24;
  final key = GlobalKey<FormState>();
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: const Text('Restrict chat posting'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: member,
                decoration: const InputDecoration(labelText: 'Member UID'),
                validator: (v) =>
                    v == null || v.trim().isEmpty || v.contains('/')
                    ? 'Enter valid member UID'
                    : null,
              ),
              TextFormField(
                controller: reason,
                maxLength: 240,
                decoration: const InputDecoration(labelText: 'Reason'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Reason required' : null,
              ),
              DropdownButton<int>(
                value: hours,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 hour')),
                  DropdownMenuItem(value: 24, child: Text('24 hours')),
                  DropdownMenuItem(value: 168, child: Text('7 days')),
                  DropdownMenuItem(value: 720, child: Text('30 days')),
                ],
                onChanged: (v) => setState(() => hours = v ?? 24),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState?.validate() == true) Navigator.pop(c, true);
            },
            child: const Text('Review'),
          ),
        ],
      ),
    ),
  );
  final target = member.text.trim(), why = reason.text.trim();
  member.dispose();
  reason.dispose();
  if (result != true || !context.mounted) return;
  if (!await _confirm(
    context,
    'Restrict $target from posting and reacting for $hours hours?',
  )) {
    return;
  }
  if (!context.mounted) return;
  try {
    await FirebaseFirestore.instance
        .collection('chat_restrictions')
        .doc(target)
        .set({
          'until': Timestamp.fromDate(
            DateTime.now().add(Duration(hours: hours)),
          ),
          'reason': why,
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedBy': ref.read(currentFirebaseUserProvider)!.uid,
        });
    if (context.mounted) _feedback(context, 'Posting restriction saved');
  } catch (e) {
    if (context.mounted) _feedback(context, 'Restriction failed: $e');
  }
}

class _Restrictions extends ConsumerWidget {
  const _Restrictions();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chat_restrictions')
          .limit(100)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Restrictions unavailable.');
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final active = snapshot.data!.docs.where(
          (d) =>
              (d.data()['until'] as Timestamp?)?.toDate().isAfter(
                DateTime.now(),
              ) ==
              true,
        );
        if (active.isEmpty) {
          return const Text('No active restrictions in the loaded records.');
        }
        return Column(
          children: [
            for (final d in active)
              ListTile(
                title: Text(d.id),
                subtitle: Text(
                  '${d.data()['reason']} · until ${(d.data()['until'] as Timestamp).toDate().toLocal()}',
                ),
                trailing: TextButton(
                  child: const Text('Lift'),
                  onPressed: () async {
                    if (!await _confirm(
                      context,
                      'Lift posting restriction for ${d.id}?',
                    )) {
                      return;
                    }
                    if (!context.mounted) return;
                    try {
                      await d.reference.update({
                        'until': Timestamp.fromDate(
                          DateTime.fromMillisecondsSinceEpoch(0),
                        ),
                        'reason': 'Restriction lifted',
                        'updatedAt': FieldValue.serverTimestamp(),
                        'updatedBy': ref.read(currentFirebaseUserProvider)!.uid,
                      });
                      if (context.mounted) {
                        _feedback(context, 'Restriction lifted');
                      }
                    } catch (e) {
                      if (context.mounted) {
                        _feedback(context, 'Action failed: $e');
                      }
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
