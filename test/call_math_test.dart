import 'package:boyce_armory/core/data/macro_calendar.dart';
import 'package:boyce_armory/core/models/ticker_outlook_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DirectionCall call({String horizon = 'day', OutlookBias dir = OutlookBias.up}) => DirectionCall(
        id: 'x',
        engine: horizon == 'day' ? 'dayvol' : 'dip',
        dir: dir,
        horizon: horizon,
        price: 100,
        atr: 10,
        // Mon Dec 21 2026, 10:00 AM ET (15:00 UTC).
        at: DateTime.utc(2026, 12, 21, 15),
      );

  test('day call: lines at 0.1 ATR, window ends 4 PM ET', () {
    final DirectionCall c = call();
    expect(c.wrongPrice, 99);
    expect(callHitPrice(c), 101);
    expect(callProgress(c, 100), 0.5);
    expect(callProgress(c, 105), 1.0);
    expect(callDeadline(c)!.toUtc(), DateTime.utc(2026, 12, 21, 21));
  });

  test('swing call: 0.5 ATR lines, 10 trading days skips weekends', () {
    final DirectionCall c = call(horizon: '10d', dir: OutlookBias.down);
    expect(c.wrongPrice, 105);
    expect(callHitPrice(c), 95);
    expect(callProgress(c, 95), 1.0);
    // Skips Christmas and New Year's Day.
    expect(callDeadline(c)!.toUtc(), DateTime.utc(2027, 1, 6, 21));
  });

  test('day call on the Dec 24 early close ends at 1 PM ET', () {
    final DirectionCall c = DirectionCall(id: 'e', engine: 'dayvol', dir: OutlookBias.up, horizon: 'day', price: 100, atr: 10, at: DateTime.utc(2026, 12, 24, 15));
    expect(callDeadline(c)!.toUtc(), DateTime.utc(2026, 12, 24, 18));
    expect(marketOpenAt(DateTime.utc(2026, 12, 24, 18, 30)), isFalse);
    expect(marketOpenAt(DateTime.utc(2026, 12, 25, 16)), isFalse);
  });

  test('macro events in the next day', () {
    final List<({MacroEvent event, int inDays})> e = macroEventsAhead(DateTime(2027, 1, 12), days: 1);
    expect(e.single.event.kind, 'cpi');
    expect(e.single.inDays, 1);
  });
}
