import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/remote_content.dart';

class RemoteContentCard extends ConsumerWidget {
  const RemoteContentCard({super.key, required this.slot});
  final ContentSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = remoteVerified(ref.watch(remotePublishedProvider(slot)));
    if (record == null || !record.published) return const SizedBox.shrink();
    return ContentPreview(slot: slot, copy: record.copy!);
  }
}

class ContentPreview extends StatelessWidget {
  const ContentPreview({super.key, required this.slot, required this.copy});
  final ContentSlot slot;
  final ContentCopy copy;
  @override
  Widget build(BuildContext context) {
    final icon = switch (slot) {
      ContentSlot.banner => Icons.info_outline,
      ContentSlot.announcement => Icons.campaign_outlined,
      ContentSlot.market => Icons.show_chart,
      ContentSlot.faq => Icons.help_outline,
      ContentSlot.onboarding => Icons.school_outlined,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.graphite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.steel),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppColors.gold, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    copy.title,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              copy.body,
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
