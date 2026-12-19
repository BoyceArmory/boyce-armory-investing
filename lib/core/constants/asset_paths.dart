/// Single source of truth for asset paths. Every reference to an asset path
/// should flow through here so renames are mechanical.
class AssetPaths {
  AssetPaths._();

  // --- Brand / logos ---
  /// Full Boyce Armory wordmark/logo (used on splash, login, large headers).
  static const String brandLogo = 'assets/logo.png';
  static const String splashLogo = 'assets/branding/splash_logo.png';
  static const String appIcon = 'assets/branding/app_icon.png';
  static const String appIconForeground =
      'assets/branding/app_icon_foreground.png';

  // --- Card backgrounds ---
  static const String bgBullCall = 'assets/backgrounds/bull_call_bg.png';
  static const String bgBearPut = 'assets/backgrounds/bear_put_bg.png';
  static const String bgClosedWin = 'assets/backgrounds/closed_win_bg.png';
  static const String bgClosedLoss = 'assets/backgrounds/closed_loss_bg.png';
  static const String bgSmartMoneyBull =
      'assets/backgrounds/smart_money_bull.png';
  static const String bgSmartMoneyBear =
      'assets/backgrounds/smart_money_bear.png';
  /// Neutral plain-art background used on the Lesson of the Day card.
  /// Generic enough to sit under any lesson copy without competing.
  static const String bgPlainCard =
      'assets/backgrounds/blank_backgrounds_plain.png';

  // --- Lesson hero images ---
  static const String learnDir = 'assets/learn/';
  static const String learnBreakdown = '${learnDir}breakdown.png';
  static const String learnBreakout = '${learnDir}breakout.png';
  static const String learnBullFlag = '${learnDir}bull_flag.png';
  static const String learnCallsVsPuts = '${learnDir}calls_vs_puts.png';
  static const String learnDiscipline = '${learnDir}discipline.png';
  static const String learnEma = '${learnDir}ema.png';
  static const String learnFakeBreakout = '${learnDir}fake_breakout.png';
  static const String learnFomo = '${learnDir}fomo.png';
  static const String learnHowToReadAlerts =
      '${learnDir}how_to_read_alerts.png';
  static const String learnOvertrading = '${learnDir}overtrading.png';
  static const String learnPullbackEntry = '${learnDir}pullback_entry.png';
  static const String learnRangeBreak = '${learnDir}range_break.png';
  static const String learnResistanceRejection =
      '${learnDir}resistance_rejection.png';
  static const String learnReversal = '${learnDir}reversal.png';
  static const String learnSupportBounce = '${learnDir}support_bounce.png';
  static const String learnSupportResistance =
      '${learnDir}support_resistance.png';
  static const String learnTrendContinuation =
      '${learnDir}trend_continuation.png';
  static const String learnVolume = '${learnDir}volume.png';
  static const String learnVwap = '${learnDir}vwap.png';
  // Options-themed hero images (added May 2026).
  static const String learnStrikesExpiration =
      '${learnDir}strikes_and_expiration.png';
  static const String learnOptionPricing =
      '${learnDir}whatmovesanoptionprice.png';
  static const String learnGreeks =
      '${learnDir}the_greeks_delta_theta_gamma.png';
  // Position-sizing hero (filename keeps the user's spelling).
  static const String learnPositionSizing = '${learnDir}postion_sizing.png';
  // Lesson diagrams added Dec 19 2026 (direction-call era).
  static const String learnDirectionCard = '${learnDir}direction_card.png';
  static const String learnDayVsSwing = '${learnDir}day_vs_swing.png';
  static const String learnTrackRecord = '${learnDir}track_record.png';
  static const String learnDirectionToTrade = '${learnDir}direction_to_trade.png';
  static const String learnOptionLiquidity = '${learnDir}option_liquidity.png';
  static const String learnDebitSpread = '${learnDir}debit_spread.png';
  static const String learnRsiMacd = '${learnDir}rsi_macd.png';
  static const String learnRelativeStrength = '${learnDir}relative_strength.png';
  static const String learnGaps = '${learnDir}gaps.png';
  static const String learnMultiTimeframe = '${learnDir}multi_timeframe.png';
  static const String learnAtrStops = '${learnDir}atr_stops.png';

  // --- Quick-action button artwork ---
  // btnHotTrades removed Aug 2026 along with the Hot Trades tab/screen.
  // The asset file (assets/buttons/hot_trades_button.png) is unused now;
  // safe to delete it from disk and pubspec.yaml's assets list.
  static const String btnScanner = 'assets/buttons/scanner_button.png';
  static const String btnChat = 'assets/buttons/chat_button.png';
  static const String btnLearn = 'assets/buttons/learn_button.png';
  /// Premarket Watchlist quick-action button. Created May 30 2026.
  static const String btnPremarket = 'assets/buttons/watch_list_pre.png';
  /// Market News quick-action button. If the PNG asset hasn't been created
  /// yet, the tile falls back to an icon + label (see
  /// QuickActionGrid._ActionTile.errorBuilder).
  static const String btnNews = 'assets/buttons/news_button.png';

  // --- Chat room icons ---
  static const String chatRoomAdminBuys = 'assets/buttons/admin_buy_button.png';
  static const String chatRoomGeneral = 'assets/buttons/general_chat.png';
  static const String chatRoomGains = 'assets/buttons/show_gains.png';
  static const String chatRoomQuestions = 'assets/buttons/questions.png';
  static const String chatRoomWatchlist = 'assets/buttons/watchlist_talk.png';

  // --- Screen banner headers ---
  static const String headerHome = 'assets/headers/home_banner.png';
  static const String headerProfile = 'assets/headers/profile_header.png';
  static const String headerChatRoom = 'assets/headers/chat_room_header.png';

  // --- Ticker logos ---
  /// Build the ticker logo asset path for a symbol.
  /// e.g. tickerLogo('AAPL') -> 'assets/ticker_logos/AAPL.png'
  static String tickerLogo(String symbol) =>
      'assets/ticker_logos/${symbol.toUpperCase()}.png';
}
