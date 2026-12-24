import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_state_provider.dart';
import 'academy_content.dart';

class AcademyRepository {
  AcademyRepository(this.db);
  final FirebaseFirestore db;

  String newId() => db.collection(academyDrafts).doc().id;
  Stream<List<AcademyEntry>> entries(String path) =>
      db.collection(path).snapshots().map((snapshot) {
        final items = <AcademyEntry>[];
        for (final doc in snapshot.docs) {
          final data = doc.data();
          // Never mix draft data into the member catalog even if malformed.
          if (path == academyPublications &&
              !{'published', 'hidden'}.contains(data['status'])) {
            continue;
          }
          if (path == academyDrafts && data['status'] != 'draft') continue;
          final entry = AcademyEntry.parse(doc.id, data);
          if (entry != null) items.add(entry);
        }
        items.sort((a, b) => a.id.compareTo(b.id));
        return items;
      });

  Stream<Uint8List?> image(String id) => db
      .collection(academyImages)
      .doc(id)
      .snapshots()
      .map(
        (doc) => decodeAcademyImage(
          doc.data()?['base64'] is String
              ? doc.data()!['base64'] as String
              : '',
        ),
      );

  Future<void> save(
    AcademyEntry entry,
    String uid, {
    required bool publish,
  }) async {
    final error = entry.validationError;
    if (error != null) throw StateError(error);
    if (entry.hasImage && decodeAcademyImage(entry.imageBase64) == null) {
      throw StateError('Choose a valid image under 300 KB.');
    }
    final draft = db.collection(academyDrafts).doc(entry.id);
    final live = db.collection(academyPublications).doc(entry.id);
    final image = db.collection(academyImages).doc(entry.id);
    await db.runTransaction((tx) async {
      final oldDraft = await tx.get(draft);
      final oldLive = await tx.get(live);
      final current =
          oldDraft.data()?['revision'] ?? oldLive.data()?['revision'] ?? 0;
      if (current != entry.revision) {
        throw StateError(
          'This lesson changed elsewhere. Reopen it and try again.',
        );
      }
      final next = entry.revision + 1;
      tx.set(draft, {
        ...entry.contentMap('draft', next),
        'imageBase64': entry.imageBase64,
        'updatedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (publish) {
        tx.set(live, {
          ...entry.contentMap('published', next),
          'updatedBy': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        if (entry.hasImage) {
          tx.set(image, {'base64': entry.imageBase64});
        } else {
          tx.delete(image);
        }
      }
    });
  }

  Future<void> hide(AcademyEntry entry, String uid) async {
    final live = db.collection(academyPublications).doc(entry.id);
    final draft = db.collection(academyDrafts).doc(entry.id);
    await db.runTransaction((tx) async {
      final oldDraft = await tx.get(draft);
      final oldLive = await tx.get(live);
      final current =
          oldDraft.data()?['revision'] ?? oldLive.data()?['revision'] ?? 0;
      if (current != entry.revision) {
        throw StateError('This lesson changed elsewhere. Reopen it.');
      }
      // Preserve a private copy for restoration even when hiding a bundled lesson.
      tx.set(draft, {
        ...entry.contentMap('draft', entry.revision + 1),
        'imageBase64': entry.imageBase64,
        'updatedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(live, {
        'status': 'hidden',
        'sectionId': entry.sectionId,
        'revision': entry.revision + 1,
        'updatedBy': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // Retain the private draft image; public image no longer readable.
      tx.delete(db.collection(academyImages).doc(entry.id));
    });
  }
}

final academyRepositoryProvider = Provider<AcademyRepository>(
  (ref) => AcademyRepository(FirebaseFirestore.instance),
);

final academyPublishedProvider = StreamProvider<List<AcademyEntry>>((ref) {
  if (!ref.watch(hasPremiumAccessProvider) ||
      ref.watch(currentFirebaseUserProvider) == null) {
    return Stream.value(const []);
  }
  return ref.watch(academyRepositoryProvider).entries(academyPublications);
});

final academyDraftProvider = StreamProvider.autoDispose<List<AcademyEntry>>((
  ref,
) {
  if (!ref.watch(isAdminProvider) ||
      ref.watch(currentFirebaseUserProvider) == null) {
    return Stream.value(const []);
  }
  return ref.watch(academyRepositoryProvider).entries(academyDrafts);
});

final academyImageProvider = StreamProvider.autoDispose
    .family<Uint8List?, String>((ref, id) {
      if (!ref.watch(hasPremiumAccessProvider) ||
          ref.watch(currentFirebaseUserProvider) == null) {
        return Stream.value(null);
      }
      return ref.watch(academyRepositoryProvider).image(id);
    });
