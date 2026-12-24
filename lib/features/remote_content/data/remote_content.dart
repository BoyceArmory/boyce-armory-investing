import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_state_provider.dart';

enum ContentSlot {
  banner('home_banner', 'Home banner', 600),
  announcement('home_announcement', 'Home announcement', 1200),
  market('market_notice', 'Market notice', 1200),
  faq('faq', 'FAQ / Help', 4000),
  onboarding('getting_started', 'Getting started', 4000);

  const ContentSlot(this.id, this.label, this.maxBody);
  final String id;
  final String label;
  final int maxBody;
}

const contentDrafts = 'remote_content_drafts';
const contentPublications = 'remote_content_publications';
const contentHistory = 'remote_content_history';

class ContentCopy {
  const ContentCopy(this.title, this.body);
  final String title;
  final String body;

  String? validate(ContentSlot slot) {
    if (title.trim().isEmpty || title.length > 100) {
      return 'Enter a title (1–100 characters).';
    }
    if (body.trim().isEmpty || body.length > slot.maxBody) {
      return 'Enter text (1–${slot.maxBody} characters).';
    }
    return null;
  }

  Map<String, dynamic> toMap() => {'title': title, 'body': body};

  static ContentCopy? parse(Object? raw, ContentSlot slot) {
    if (raw is! Map || raw['title'] is! String || raw['body'] is! String) {
      return null;
    }
    final copy = ContentCopy(raw['title'] as String, raw['body'] as String);
    return copy.validate(slot) == null ? copy : null;
  }
}

class ContentRecord {
  const ContentRecord({
    required this.revision,
    required this.status,
    this.copy,
    this.updatedAt,
    this.actor,
  });
  final int revision;
  final String status;
  final ContentCopy? copy;
  final DateTime? updatedAt;
  final String? actor;
  bool get published => status == 'published' && copy != null;
  static const absent = ContentRecord(revision: 0, status: 'absent');

  static ContentRecord? parse(
    Map<String, dynamic>? raw,
    ContentSlot slot, {
    required bool draft,
  }) {
    if (raw == null) return absent;
    final revision = raw['revision'];
    final status = raw['status'];
    if (revision is! int ||
        revision < 1 ||
        !(draft
            ? status == 'draft'
            : status == 'published' || status == 'hidden')) {
      return null;
    }
    final copy = status == 'hidden' ? null : ContentCopy.parse(raw, slot);
    if (status != 'hidden' && copy == null) return null;
    return ContentRecord(
      revision: revision,
      status: status as String,
      copy: copy,
      updatedAt: raw['updatedAt'] is Timestamp
          ? (raw['updatedAt'] as Timestamp).toDate()
          : null,
      actor: raw['updatedBy'] is String ? raw['updatedBy'] as String : null,
    );
  }
}

class RemoteContentRepository {
  RemoteContentRepository(this.db);
  final FirebaseFirestore db;
  DocumentReference<Map<String, dynamic>> _draft(ContentSlot s) =>
      db.collection(contentDrafts).doc(s.id);
  DocumentReference<Map<String, dynamic>> _live(ContentSlot s) =>
      db.collection(contentPublications).doc(s.id);
  CollectionReference<Map<String, dynamic>> _history(ContentSlot s) =>
      db.collection(contentHistory).doc(s.id).collection('revisions');

  Stream<ContentRecord?> watch(ContentSlot s, {required bool draft}) =>
      (draft ? _draft(s) : _live(s))
          .snapshots(includeMetadataChanges: true)
          .map((snap) {
            if (snap.metadata.isFromCache || snap.metadata.hasPendingWrites) {
              return null;
            }
            return ContentRecord.parse(snap.data(), s, draft: draft);
          });

  Stream<List<ContentRecord>?> history(ContentSlot s) =>
      _history(s)
          .orderBy('publication.revision', descending: true)
          .limit(20)
          .snapshots(includeMetadataChanges: true)
          .map((snap) {
            if (snap.metadata.isFromCache || snap.metadata.hasPendingWrites) {
              return null;
            }
            final records = <ContentRecord>[];
            for (final d in snap.docs) {
              final raw = d.data()['publication'];
              if (raw is! Map) continue;
              final record = ContentRecord.parse(
                Map<String, dynamic>.from(raw),
                s,
                draft: false,
              );
              if (record == null) continue;
              records.add(
                ContentRecord(
                  revision: record.revision,
                  status: record.status,
                  copy: record.copy,
                  updatedAt: record.updatedAt,
                  actor: d.data()['actor'] is String
                      ? d.data()['actor'] as String
                      : null,
                ),
              );
            }
            return records;
          });

  // Expected revisions protect against overwriting edits from another phone.
  // Publishing and an immutable history event are an atomic pair.
  Future<void> change(
    ContentSlot slot,
    String uid,
    ContentCopy copy, {
    required int draftRevision,
    required int liveRevision,
    required String action,
  }) async {
    if (!{'save', 'publish', 'hide'}.contains(action)) {
      throw StateError('Unknown action.');
    }
    if (action != 'hide') {
      final error = copy.validate(slot);
      if (error != null) throw StateError(error);
    }
    final draft = _draft(slot);
    final live = _live(slot);
    final event = _history(slot).doc();
    await db.runTransaction((tx) async {
      final currentDraft = await tx.get(draft);
      final currentLive = await tx.get(live);
      final d = ContentRecord.parse(currentDraft.data(), slot, draft: true);
      final l = ContentRecord.parse(currentLive.data(), slot, draft: false);
      if (d == null ||
          l == null ||
          d.revision != draftRevision ||
          l.revision != liveRevision) {
        throw StateError('Content changed elsewhere. Reopen this editor.');
      }
      if (action != 'hide') {
        tx.set(draft, {
          ...copy.toMap(),
          'status': 'draft',
          'revision': draftRevision + 1,
          'updatedBy': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      if (action != 'save') {
        if (action == 'hide' && !l.published) {
          throw StateError('Nothing is published.');
        }
        final publication = <String, dynamic>{
          'status': action == 'hide' ? 'hidden' : 'published',
          'revision': liveRevision + 1,
          'eventId': event.id,
          'updatedAt': FieldValue.serverTimestamp(),
          if (action == 'publish') ...copy.toMap(),
        };
        tx.set(live, publication);
        tx.set(event, {'publication': publication, 'actor': uid});
      }
    });
  }
}

final remoteContentRepositoryProvider = Provider<RemoteContentRepository>(
  (ref) => RemoteContentRepository(FirebaseFirestore.instance),
);
final remotePublishedProvider = StreamProvider.autoDispose
    .family<ContentRecord?, ContentSlot>((ref, slot) {
      if (ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return ref
          .watch(remoteContentRepositoryProvider)
          .watch(slot, draft: false);
    });
final remoteDraftProvider = StreamProvider.autoDispose
    .family<ContentRecord?, ContentSlot>((ref, slot) {
      if (!ref.watch(isAdminProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return ref
          .watch(remoteContentRepositoryProvider)
          .watch(slot, draft: true);
    });
final remoteHistoryProvider = StreamProvider.autoDispose
    .family<List<ContentRecord>?, ContentSlot>((ref, slot) {
      if (!ref.watch(isAdminProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return ref.watch(remoteContentRepositoryProvider).history(slot);
    });
T? remoteVerified<T>(AsyncValue<T?> value) =>
    value.isLoading || value.hasError ? null : value.asData?.value;
