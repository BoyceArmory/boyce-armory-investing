import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/price_alerts.dart';

/// Ticker page: the user's price alerts for this symbol, plus "Add alert".
class PriceAlertsPanel extends ConsumerWidget {
  const PriceAlertsPanel({super.key, required this.symbol, required this.price});
  final String symbol;
  final double? price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<PriceAlert>> alerts = ref.watch(priceAlertsProvider(symbol));
    final List<PriceAlert> list = alerts.asData?.value ?? const <PriceAlert>[];
    final List<PriceAlert> active = list.where((PriceAlert a) => a.isActive).toList();
    final List<PriceAlert> hit = list.where((PriceAlert a) => !a.isActive).take(3).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.graphite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.steel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.notifications_active_outlined, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'PRICE ALERTS',
                  style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1),
                ),
              ),
              TextButton.icon(
                onPressed: () => _add(context, ref),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add alert'),
                style: TextButton.styleFrom(foregroundColor: AppColors.gold, visualDensity: VisualDensity.compact),
              ),
            ],
          ),
          if (alerts.isLoading && list.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(minHeight: 2),
            )
          else if (active.isEmpty && hit.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Get one push when the price reaches a level you pick. Checked every minute during market hours.',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
              ),
            ),
          for (final PriceAlert a in active)
            _Row(
              icon: a.isAbove ? Icons.north_east : Icons.south_east,
              color: a.isAbove ? AppColors.bullish : AppColors.bearish,
              text: '${a.isAbove ? 'Above' : 'Below'} ${Formatters.price(a.price)}',
              trailing: IconButton(
                tooltip: 'Remove alert',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18, color: AppColors.textTertiary),
                onPressed: () async {
                  try {
                    await ref.read(priceAlertsRepositoryProvider).cancel(a.id);
                  } catch (_) {}
                  ref.invalidate(priceAlertsProvider(symbol));
                },
              ),
            ),
          for (final PriceAlert a in hit)
            _Row(
              icon: Icons.check_circle_outline,
              color: AppColors.textTertiary,
              text: 'Hit ${Formatters.price(a.price)}${a.hitAt == null ? '' : ' · ${Formatters.timeAgo(a.hitAt!)}'}',
            ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final double? target = await showDialog<double>(
      context: context,
      builder: (BuildContext c) => _AddDialog(symbol: symbol, price: price),
    );
    if (target == null || !context.mounted) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(priceAlertsRepositoryProvider).create(symbol, target);
      final bool above = price == null || target >= price!;
      messenger.showSnackBar(SnackBar(
        content: Text('Alert set: $symbol ${above ? 'above' : 'below'} ${Formatters.price(target)}'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(priceAlertError(e))));
    }
    ref.invalidate(priceAlertsProvider(symbol));
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.color, required this.text, this.trailing});
  final IconData icon;
  final Color color;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _AddDialog extends StatefulWidget {
  const _AddDialog({required this.symbol, required this.price});
  final String symbol;
  final double? price;

  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  late final TextEditingController _c =
      TextEditingController(text: widget.price == null ? '' : widget.price!.toStringAsFixed(2));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_c.text.trim().replaceAll(r'$', '').replaceAll(',', ''));

  @override
  Widget build(BuildContext context) {
    final double? v = _value;
    final double? now = widget.price;
    final String hint = v == null || now == null
        ? ''
        : v >= now
            ? 'Push when ${widget.symbol} rises to ${Formatters.price(v)}'
            : 'Push when ${widget.symbol} falls to ${Formatters.price(v)}';
    return AlertDialog(
      backgroundColor: AppColors.graphite,
      title: Text('Price alert for ${widget.symbol}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (now != null)
            Text('Now ${Formatters.price(now)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[0-9.,$]'))],
            decoration: const InputDecoration(prefixText: r'$ ', labelText: 'Alert price'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(hint, style: const TextStyle(color: AppColors.textTertiary, fontSize: 12)),
        ],
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: v == null || v <= 0 ? null : () => Navigator.of(context).pop(v),
          child: const Text('Set alert'),
        ),
      ],
    );
  }
}
