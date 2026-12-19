// Dec 19 2026: market-wide events shown as chips on the ticker cards.
// Sources: Federal Reserve FOMC calendar (2027 schedule, revised Nov 12 2026;
// the rate decision comes on the second meeting day at 2:00 PM ET) and the
// BLS CPI release schedule (8:30 AM ET). Update each December for next year.

class MacroEvent {
  const MacroEvent(this.kind, this.date, this.label);

  /// 'fed' or 'cpi'.
  final String kind;

  /// New York date, yyyy-mm-dd.
  final String date;
  final String label;
}

const List<MacroEvent> kMacroEvents = <MacroEvent>[
  // FOMC rate decisions (second day of each meeting).
  MacroEvent('fed', '2027-01-27', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2027-03-17', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2027-04-28', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2027-06-09', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2027-07-28', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2027-09-15', 'Fed decision 2 PM ET'),
  // Oct 26-27 2027 is a strategy meeting with no policy decision planned.
  MacroEvent('fed', '2027-11-17', 'Fed decision 2 PM ET'),
  MacroEvent('fed', '2028-01-26', 'Fed decision 2 PM ET'),
  // CPI releases.
  MacroEvent('cpi', '2027-01-13', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-02-11', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-03-10', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-04-13', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-05-12', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-06-10', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-07-14', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-08-11', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-09-14', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-10-14', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-11-10', 'CPI 8:30 AM ET'),
  MacroEvent('cpi', '2027-12-10', 'CPI 8:30 AM ET'),
];

/// Events from `nyToday` through `days` calendar days ahead, soonest first.
/// `nyToday` is a New York date (only year/month/day are used).
List<({MacroEvent event, int inDays})> macroEventsAhead(DateTime nyToday, {int days = 2}) {
  final DateTime today = DateTime.utc(nyToday.year, nyToday.month, nyToday.day);
  final List<({MacroEvent event, int inDays})> out = <({MacroEvent event, int inDays})>[];
  for (final MacroEvent e in kMacroEvents) {
    final DateTime? d = DateTime.tryParse('${e.date}T00:00:00Z');
    if (d == null) continue;
    final int n = d.difference(today).inDays;
    if (n >= 0 && n <= days) out.add((event: e, inDays: n));
  }
  out.sort((a, b) => a.inDays.compareTo(b.inDays));
  return out;
}
