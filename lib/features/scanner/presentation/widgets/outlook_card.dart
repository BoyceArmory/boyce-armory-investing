import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/models/ticker_outlook_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';

/// Dec 17 2026: permanent per-ticker Outlook card.
/// Top: ticker, price and a status badge (LIVE / NOT UPDATING / CLOSED).
/// Middle: the live day + week trend (UP / DOWN, a description of what the
/// stock is doing now, not a forecast) beside the latest direction call
/// (Dec 18: UP / DOWN over a stated window, no options). Then the 5m / 15m /
/// 30m agreement dots and any warning chips. Bottom: how often this ticker's
/// direction calls hit (or, before any are graded, how often the 10am trend held).
class OutlookCard extends StatelessWidget {
  const OutlookCard({
    super.key,
    required this.outlook,
    required this.status,
    required this.onTap,
  });

  final TickerOutlook outlook;
  final OutlookStatus status;
  final VoidCallback onTap;

  static const double height = 196;

  static Color biasColor(OutlookBias b) => switch (b) {
        OutlookBias.up => AppColors.bullish,
        OutlookBias.down => AppColors.bearish,
        OutlookBias.neutral => AppColors.textTertiary,
      };

  @override
  Widget build(BuildContext context) {
    final TickerOutlook o = outlook;
    final bool down = status == OutlookStatus.notUpdating;
    final bool live = status == OutlookStatus.live;
    final OutlookEvent? ev = o.lastEvent;
    final Color border = down
        ? AppColors.bearish
        : live
            ? biasColor(o.day.bias).withValues(alpha: 0.45)
            : AppColors.steel;

    return Material(
      color: AppColors.graphite,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 292,
          height: height,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: down ? 1.5 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    o.symbol,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (o.price != null)
                    Text(
                      Formatters.price(o.price),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const Spacer(),
                  StatusBadge(status: status),
                ],
              ),
              if (down) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  o.mainReadAt == null
                      ? 'No data received yet. This card is not working.'
                      : 'No new data since ${DateFormat('h:mm a').format(o.mainReadAt!)}. This card is not working right now.',
                  maxLines: 2,
                  style: const TextStyle(
                    color: AppColors.bearish,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Opacity(
                opacity: down ? 0.4 : 1,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Eyebrow(live ? 'TREND NOW' : 'LAST TREND'),
                          const SizedBox(height: 4),
                          _ReadRow(label: 'Day', read: o.day, has: o.hasRead),
                          const SizedBox(height: 4),
                          _ReadRow(label: 'Week', read: o.week, has: o.hasRead),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 58,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: AppColors.steel,
                    ),
                    Expanded(child: _DirectionBox(call: o.currentDirection)),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: <Widget>[
                  TimeframeDots(outlook: o),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        children: <Widget>[
                          if (o.weakening && live)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: OutlookChip(text: 'Weakening', color: AppColors.warning),
                            ),
                          if (ev != null && ev.label.isNotEmpty && live)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: OutlookChip(
                                text: '${ev.label} · ${ev.tf}m',
                                color: ev.bullish ? AppColors.bullish : AppColors.bearish,
                              ),
                            ),
                          if (o.earningsSoon)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: OutlookChip(
                                text: o.earningsInDays == 0
                                    ? 'Earnings today'
                                    : 'Earnings in ${o.earningsInDays}d',
                                color: AppColors.info,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                accuracyLine(o),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Direction calls hit 6 of 10 (60%)", else "10am trend held 12 of 18 (67%) · always UP 10"
  static String accuracyLine(TickerOutlook o) {
    final DirectionTally d = o.directionAll;
    if (d.calls > 0) return 'Direction calls hit ${d.label}';
    final Tally t = o.dayRecent;
    if (t.total == 0) return '10am trend held to close: no scored days yet';
    return '10am trend held ${t.label} · always UP ${t.baseHits}';
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final OutlookStatus status;

  @override
  Widget build(BuildContext context) {
    final (String text, Color color) = switch (status) {
      OutlookStatus.live => ('LIVE', AppColors.bullish),
      OutlookStatus.notUpdating => ('NOT UPDATING', AppColors.bearish),
      OutlookStatus.marketClosed => (marketClosedLabel(DateTime.now()), AppColors.textTertiary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (status != OutlookStatus.marketClosed) ...<Widget>[
            Icon(
              status == OutlookStatus.live ? Icons.circle : Icons.error_outline,
              size: status == OutlookStatus.live ? 7 : 11,
              color: color,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.4),
          ),
        ],
      ),
    );
  }
}

/// "OPENS 9:30 ET", "FIRST READ 10:00 ET" or "MARKET CLOSED".
String marketClosedLabel(DateTime now) {
  final DateTime ny = nyTime(now);
  final bool weekday = ny.weekday != DateTime.saturday && ny.weekday != DateTime.sunday;
  final int mins = ny.hour * 60 + ny.minute;
  if (weekday && mins < 9 * 60 + 30) return 'OPENS 9:30 ET';
  if (weekday && mins < 10 * 60 + 15) return 'FIRST READ 10:00 ET';
  return 'MARKET CLOSED';
}

/// Three dots for the 5m / 15m / 30m reads: green up, red down, grey neutral.
class TimeframeDots extends StatelessWidget {
  const TimeframeDots({super.key, required this.outlook});
  final TickerOutlook outlook;

  @override
  Widget build(BuildContext context) {
    Widget dot(String tf) {
      final TfRead? r = outlook.tfs[tf];
      final Color c = r == null ? AppColors.textDisabled : OutlookCard.biasColor(r.bias);
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('${tf}m',
                style: const TextStyle(color: AppColors.textTertiary, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(width: 3),
            Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          ],
        ),
      );
    }

    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[dot('5'), dot('15'), dot('30')]);
  }
}

class _ReadRow extends StatelessWidget {
  const _ReadRow({required this.label, required this.read, required this.has});
  final String label;
  final OutlookRead read;
  final bool has;

  @override
  Widget build(BuildContext context) {
    final Color c = has ? OutlookCard.biasColor(read.bias) : AppColors.textDisabled;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 38,
          child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
        Icon(
          read.bias == OutlookBias.up
              ? Icons.arrow_upward_rounded
              : read.bias == OutlookBias.down
                  ? Icons.arrow_downward_rounded
                  : Icons.remove_rounded,
          size: 14,
          color: c,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            has ? read.bias.word : '—',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _DirectionBox extends StatelessWidget {
  const _DirectionBox({required this.call});
  final DirectionCall? call;

  @override
  Widget build(BuildContext context) {
    final DirectionCall? c = call;
    if (c == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow('DIRECTION CALL'),
          SizedBox(height: 4),
          Text('No call yet', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          SizedBox(height: 2),
          Text('Fires on setups only',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textDisabled, fontSize: 11)),
        ],
      );
    }
    final Color dirColor = OutlookCard.biasColor(c.dir);
    final Color resColor = switch (c.result) {
      'hit' => AppColors.bullish,
      'miss' => AppColors.bearish,
      'flat' => AppColors.textTertiary,
      _ => AppColors.gold,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Eyebrow('DIRECTION CALL'),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Icon(
              c.dir == OutlookBias.up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              size: 14,
              color: dirColor,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                '${c.dir.word} · ${c.windowShort}',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: dirColor, fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${c.price == null ? '' : 'from ${Formatters.price(c.price)}'}'
          '${c.at == null ? '' : ' · ${Formatters.timeAgo(c.at!)}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          c.isOpen ? 'Open' : '${c.resultWord} ${c.moveLabel}'.trim(),
          style: TextStyle(color: resColor, fontSize: 11, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textTertiary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      );
}

class OutlookChip extends StatelessWidget {
  const OutlookChip({super.key, required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
      );
}
