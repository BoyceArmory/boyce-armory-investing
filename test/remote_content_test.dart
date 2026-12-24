import 'package:boyce_armory/core/providers/auth_state_provider.dart';
import 'package:boyce_armory/features/remote_content/data/remote_content.dart';
import 'package:boyce_armory/features/remote_content/presentation/content_manager.dart';
import 'package:boyce_armory/features/remote_content/presentation/remote_content_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const copy = ContentCopy('Market notice', 'A test announcement.');
  const record = ContentRecord(revision: 1, status: 'published', copy: copy);
  test('fixed slots and strict text limits', () {
    expect(ContentSlot.values.length, 5);
    expect(copy.validate(ContentSlot.banner), isNull);
    expect(
      const ContentCopy('', 'text').validate(ContentSlot.banner),
      isNotNull,
    );
    expect(
      ContentCopy('Title', 'x' * 601).validate(ContentSlot.banner),
      isNotNull,
    );
    expect(ContentCopy('Title', 'x' * 4000).validate(ContentSlot.faq), isNull);
  });
  test('malformed and hidden publications never expose a draft', () {
    expect(
      ContentRecord.parse(null, ContentSlot.banner, draft: false)!.revision,
      0,
    );
    expect(
      ContentRecord.parse(
        {'status': 'draft', 'revision': 1, ...copy.toMap()},
        ContentSlot.banner,
        draft: false,
      ),
      isNull,
    );
    expect(
      ContentRecord.parse(
        {'status': 'published', 'revision': 1, 'title': 7},
        ContentSlot.banner,
        draft: false,
      ),
      isNull,
    );
    final hidden = ContentRecord.parse(
      {'status': 'hidden', 'revision': 2, ...copy.toMap()},
      ContentSlot.banner,
      draft: false,
    )!;
    expect(hidden.published, false);
    expect(hidden.copy, isNull);
    expect(remoteVerified<ContentRecord>(const AsyncData(null)), isNull);
    expect(remoteVerified<ContentRecord>(const AsyncLoading()), isNull);
  });
  testWidgets(
    'published text is visible, unverified and hidden content omitted',
    (tester) async {
      Future<void> show(ContentRecord? value) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              remotePublishedProvider.overrideWith(
                (ref, slot) => Stream.value(value),
              ),
            ],
            child: const MaterialApp(
              home: Scaffold(body: RemoteContentCard(slot: ContentSlot.market)),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(record);
      expect(find.text(copy.body), findsOneWidget);
      await show(const ContentRecord(revision: 2, status: 'hidden'));
      expect(find.text(copy.body), findsNothing);
      await show(null);
      expect(find.text(copy.body), findsNothing);
    },
  );
  testWidgets('non-admin cannot view manager', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isAdminProvider.overrideWithValue(false)],
        child: const MaterialApp(home: Scaffold(body: ContentManager())),
      ),
    );
    expect(find.text('Administrator access required.'), findsOneWidget);
    expect(find.text('Home banner'), findsNothing);
  });
  testWidgets(
    'admin opens editor and restores history only into draft fields',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            isAdminProvider.overrideWithValue(true),
            remoteDraftProvider.overrideWith(
              (ref, slot) => Stream.value(ContentRecord.absent),
            ),
            remotePublishedProvider.overrideWith(
              (ref, slot) => Stream.value(record),
            ),
            remoteHistoryProvider.overrideWith(
              (ref, slot) => Stream.value([
                const ContentRecord(
                  revision: 1,
                  status: 'published',
                  copy: ContentCopy('Old title', 'Old text'),
                ),
              ]),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: ContentManager())),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home banner'));
      await tester.pumpAndSettle();
      expect(find.text('Save draft'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Restore'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Old title'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Old text'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
