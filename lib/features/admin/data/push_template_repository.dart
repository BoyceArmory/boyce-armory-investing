import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_state_provider.dart';

enum PushTemplateSlot {
  general('general', 'General announcement'),
  market('market', 'Market notice'),
  service('service', 'Service update');

  const PushTemplateSlot(this.id, this.label);
  final String id;
  final String label;
}

class PushTemplateCopy {
  const PushTemplateCopy(this.title, this.body);
  final String title;
  final String body;
  String? get error {
    if (title.trim().isEmpty || title.length > 60) {
      return 'Title required (1–60 characters).';
    }
    if (body.trim().isEmpty || body.length > 200) {
      return 'Message required (1–200 characters).';
    }
    return null;
  }
}

class PushTemplateRecord {
  const PushTemplateRecord(this.revision, this.copy);
  final int revision;
  final PushTemplateCopy copy;

  static PushTemplateRecord? parse(Map<String, dynamic>? raw) {
    if (raw == null) {
      return const PushTemplateRecord(0, PushTemplateCopy('', ''));
    }
    final revision = raw['revision'];
    if (revision is! int ||
        revision < 1 ||
        raw['title'] is! String ||
        raw['body'] is! String) {
      return null;
    }
    final copy = PushTemplateCopy(
      raw['title'] as String,
      raw['body'] as String,
    );
    return copy.error == null ? PushTemplateRecord(revision, copy) : null;
  }
}

class PushTemplateRepository {
  PushTemplateRepository(this.db);
  final FirebaseFirestore db;

  DocumentReference<Map<String, dynamic>> _ref(PushTemplateSlot slot) =>
      db.collection('admin_push_templates').doc(slot.id);
  Stream<PushTemplateRecord?> watch(PushTemplateSlot slot) =>
      _ref(slot)
          .snapshots(includeMetadataChanges: true)
          .map(
            (doc) => doc.metadata.isFromCache || doc.metadata.hasPendingWrites
                ? null
                : PushTemplateRecord.parse(doc.data()),
          );

  /// Private copy only: this collection is not consumed by notification jobs.
  Future<void> save(
    PushTemplateSlot slot,
    int revision,
    PushTemplateCopy copy,
    String uid,
  ) async {
    if (copy.error != null) throw StateError(copy.error!);
    final ref = _ref(slot);
    await db.runTransaction((tx) async {
      final current = PushTemplateRecord.parse((await tx.get(ref)).data());
      if (current == null || current.revision != revision) {
        throw StateError('Template changed elsewhere.');
      }
      tx.set(ref, {
        'title': copy.title,
        'body': copy.body,
        'revision': revision + 1,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': uid,
      });
    });
  }
}

final pushTemplateRepositoryProvider = Provider<PushTemplateRepository>(
  (ref) => PushTemplateRepository(FirebaseFirestore.instance),
);
final pushTemplateProvider = StreamProvider.autoDispose
    .family<PushTemplateRecord?, PushTemplateSlot>((ref, slot) {
      if (!ref.watch(isAdminProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return ref.watch(pushTemplateRepositoryProvider).watch(slot);
    });
