import '../../../core/constants/asset_paths.dart';
import 'lesson_models.dart';

/// Static lesson catalog. Lessons whose topics ship with hero artwork in
/// `assets/learn/` set [LearnLesson.imageAssetPath] so the detail screen
/// renders the image at the top.
const List<LearnSection> learnSections = <LearnSection>[
  LearnSection(
    id: 'foundations',
    title: 'Foundations',
    subtitle: 'How markets, brokers, and prices actually work.',
    track: LearnTrack.foundations,
    lessons: <LearnLesson>[
      LearnLesson(
        id: 'how-to-read-alerts',
        title: 'How to Read a Boyce Armory Scanner Card',
        summary:
            'One card per ticker, always on screen. The artwork, the tab and the call box each tell you something. Here is the whole card, top to bottom.',
        featured: true,
        imageAssetPath: AssetPaths.learnDirectionCard,
        imageTitle: 'Scanner card anatomy',
        bullets: <String>[
          'GREEN BULL ARTWORK: the trend read for this ticker is up right now. RED BEAR ARTWORK: the trend read is down.',
          'DAY / SWING TABS: Day shows the call for today (decided on the 10:00 ET bar). Swing shows the call for the next 10 trading days.',
          'DIRECTION CALL: UP or DOWN. That is the whole call. The scanner does not pick an option, a strike or a target for you.',
          'CALLED FROM: the stock price when the call was made. Every result is measured from this price.',
          'STATUS: Open while the window is still running, then Hit, Miss or Flat once it closes.',
          "HIT X OF Y: how many of this ticker's graded calls went the called way. Small numbers mean little; wait for a real sample.",
          "TAP THE CARD for the why: which signals agreed, the call history, and how this ticker's calls have done against the baseline.",
        ],
        body:
            'Read the card in this order. First the artwork: is the trend up or down? Second the tab: are you trading today or the next two weeks? Third the call box: is there an open call, which way, and from what price? If the stock is already far past the called-from price, you are late, and late entries are how a correct call still loses money. Last, check the record: a ticker that hits 7 of 10 is a different animal from one that hits 1 of 2. The card gives you the direction. Your job is the entry, the size and the exit.',
      ),
      LearnLesson(
        id: 'how-markets-work',
        title: 'How the Market Actually Works',
        summary:
            'Buyers, sellers, exchanges, and how price gets set in real time.',
        bullets: <String>[
          'Price is set when a buyer and seller agree on a number.',
          'Bid is what someone will pay; ask is what someone will sell for.',
          'The spread is the gap between bid and ask - tighter is better.',
          'Volume shows how many shares are actually changing hands.',
        ],
        body:
            'Every quote you see on a chart is just the last trade. Stocks dont move because of magic - they move because someone hit the bid or lifted the ask. Understanding this single fact changes how you read every chart.',
      ),
      LearnLesson(
        id: 'volume-basics',
        title: 'Volume: The Hidden Story',
        summary:
            'Volume confirms moves. A breakout on no volume is a trap.',
        imageAssetPath: AssetPaths.learnVolume,
        imageTitle: 'Volume confirmation',
        bullets: <String>[
          'Up moves on heavy volume are healthier than up moves on no volume.',
          'Reversal candles with above-average volume mean something.',
          'Compare current bar volume to the 20-bar average.',
        ],
      ),
      LearnLesson(
        id: 'reading-spy-qqq-vix',
        title: 'Reading SPY, QQQ, and the VIX',
        summary:
            'Before you trade any stock, check what the market is doing.',
        bullets: <String>[
          'SPY tracks the S&P 500 - the broad market mood.',
          'QQQ tracks the Nasdaq 100 - tech and growth.',
          'When SPY and QQQ both trend up, calls work easier. When both trend down, puts work easier.',
          'VIX above 20 = fear and choppy markets. VIX below 15 = calm and trend-friendly.',
        ],
        body:
            'Trading a stock against the market is fighting the current. If SPY is down 1% and your ticker is also down, that is the market, not your setup. If your ticker is up while SPY is down, you have relative strength - and that is one of the most reliable edges in trading. The Market Pulse card on your home screen shows all three at a glance.',
      ),
      LearnLesson(
        id: 'sector-rotation',
        title: 'Sector Rotation Basics',
        summary:
            'Money flows between sectors. Knowing where it is going matters more than picking the right stock.',
        bullets: <String>[
          'On any given day, some sectors lead and others lag.',
          'Tech leading = risk-on. Utilities and consumer staples leading = risk-off.',
          'Trade with the leading sector, not against it.',
          'The sector heatmap on your home screen shows the current rotation in real time.',
        ],
        body:
            'A great setup on a tech stock when tech is dead-last that day is going to struggle. A mediocre setup in the leading sector often works because the whole sector is pulling everything up. Sector context is free alpha - it costs nothing to check and it filters out a lot of bad trades.',
      ),
    ],
  ),
  LearnSection(
    id: 'options',
    title: 'Options 101',
    subtitle: 'Calls, puts, strikes and expirations in plain English - for your own option trades.',
    track: LearnTrack.options,
    lessons: <LearnLesson>[
      LearnLesson(
        id: 'calls-vs-puts',
        title: 'Calls vs Puts',
        summary:
            'Calls bet the stock goes up. Puts bet it goes down. Everything else builds on that.',
        featured: true,
        imageAssetPath: AssetPaths.learnCallsVsPuts,
        imageTitle: 'Calls vs Puts',
        bullets: <String>[
          'A CALL gives you the right to buy at the strike price.',
          'A PUT gives you the right to sell at the strike price.',
          'You profit when the stock moves your way faster than time decays the contract.',
          'You can sell anytime - you do not have to hold to expiration.',
        ],
      ),
      LearnLesson(
        id: 'strikes-and-expiration',
        title: 'Strikes and Expiration',
        summary:
            'Choosing a strike and an expiration IS the trade.',
        imageAssetPath: AssetPaths.learnStrikesExpiration,
        imageTitle: 'Strikes & expiration',
        bullets: <String>[
          'In-the-money: already profitable; behaves like the stock.',
          'At-the-money: closest to current price; most sensitive.',
          'Out-of-the-money: cheap; needs a real move to profit.',
          'Shorter expiration = faster decay. Longer = more breathing room.',
        ],
      ),
      LearnLesson(
        id: 'option-pricing-basics',
        title: 'What Moves an Option Price',
        summary:
            'Three things drive option prices: direction, time, and volatility.',
        imageAssetPath: AssetPaths.learnOptionPricing,
        imageTitle: 'What moves an option price',
        bullets: <String>[
          'Direction (delta): how much the option moves per \$1 in the stock.',
          'Time (theta): how much value the option loses every day.',
          'Volatility (vega): how much expected movement is priced in.',
          'If you are right on direction but volatility crashes, you can still lose.',
        ],
      ),
      LearnLesson(
        id: 'the-greeks',
        title: 'The Greeks: Delta, Theta, Gamma',
        summary:
            'Greeks measure how an option price reacts to the world around it.',
        imageAssetPath: AssetPaths.learnGreeks,
        imageTitle: 'Delta · Theta · Gamma',
        bullets: <String>[
          'Delta (0 to 1): for every \$1 the stock moves, the option moves this much. A 0.50 delta call gains ~\$0.50 if the stock goes up \$1.',
          'Theta: dollars lost per day to time decay. Higher near expiration.',
          'Gamma: how fast delta changes as the stock moves. Big near the strike.',
          'A high-delta in-the-money option behaves more like the stock. A low-delta out-of-the-money option behaves more like a lottery ticket.',
        ],
        body:
            'You do not need to do Greek math in your head. You just need to know which lever you are pulling. Buying a 0.70 delta call means you mostly care about direction and barely about IV. Buying a 0.20 delta weekly means you need a big move fast or theta eats you alive. Pick the Greek profile that matches your thesis.',
      ),
      LearnLesson(
        id: 'implied-volatility',
        title: 'What is Implied Volatility?',
        summary:
            'IV is the market\'s guess at how much a stock will move. It directly sets option prices.',
        bullets: <String>[
          'High IV = expensive options. The market expects big moves.',
          'Low IV = cheap options. The market expects calm.',
          'IV usually pumps before earnings and crashes the moment results come out (IV crush).',
          'Buying options into earnings often loses even when you are right on direction.',
        ],
        body:
            'Two traders can buy the same call at the same strike on the same day and one wins, one loses - because of what IV does next. If you buy when IV is at the high end of its range, you are paying a premium for a move the market already expects. If you buy when IV is at the low end, you are getting a discount. The Boyce Armory scanner avoids alerting calls right before earnings for exactly this reason.',
      ),
      LearnLesson(
        id: 'why-leaps',
        title: 'Why Long-Dated Options? (LEAPs)',
        summary:
            'LEAPs are options with 6+ months to expiration. They let you bet on a thesis without buying the whole stock.',
        bullets: <String>[
          'A 1-year LEAP costs a fraction of buying 100 shares but gives similar upside.',
          'Theta decay is slow on long-dated options - you have time to be right.',
          'Best for stocks you believe in long-term but do not want to commit full capital to.',
          'Trade-off: less leverage than short-dated options, but much higher probability.',
        ],
        body:
            'A LEAP on NVDA at 0.70 delta with 1 year to expiration is essentially a leveraged long-term position with built-in downside cap (you only lose what you paid). Pros use them to play multi-month themes - AI, energy transition, biotech breakthroughs. The Boyce Armory LEAP scanner runs once a day after close and only fires on the highest-conviction setups.',
      ),
      LearnLesson(
        id: 'iv-rank-vs-percentile',
        title: 'IV Rank vs IV Percentile',
        summary:
            'Both measure how expensive options are today vs the last year. They tell you different things.',
        bullets: <String>[
          'IV Rank: where today\'s IV sits between the 52-week low and high. Pure scale.',
          'IV Percentile: what % of days in the last year had a LOWER IV. Distribution-aware.',
          'A stock that spiked once and is otherwise calm: high IV rank, but moderate percentile.',
          'For ENTERING long premium, prefer LOW values on either. For SHORT premium (spreads, condors), prefer HIGH values.',
        ],
        body:
            'Imagine SPY had an IV of 10 most of the year and one panic week at 40. Today\'s IV is 25. IV Rank says 50 (you\'re in the middle of the range), but IV Percentile says 95 (you\'re higher than 95% of days). Percentile is usually the better read because outliers don\'t fool it. The Boyce Armory IV-rank card on home reports both — when they disagree wildly, the stock has had a recent vol shock and the rank number is misleading.',
      ),
      LearnLesson(
        id: 'gamma-exposure',
        title: 'Gamma and Dealer Positioning',
        summary:
            'Options dealers hedge — and that hedging creates predictable price-action behavior at certain levels.',
        bullets: <String>[
          'Dealers sell calls/puts to retail and hedge by buying/selling the underlying.',
          'When dealers are short gamma (typical near OPEX): they buy as price rises, sell as it falls → moves get amplified.',
          'When dealers are long gamma: they sell into strength, buy weakness → moves get dampened.',
          'Knowing which side dealers sit on tells you whether a breakout will rip or chop.',
        ],
        body:
            'You don\'t need to compute gamma exposure yourself — sites like SpotGamma track it and publish daily levels. What you DO need to know: same setup chart, same RSI, same MACD will play very differently in a short-gamma vs long-gamma regime. Tuesdays/Wednesdays right before monthly OPEX are usually dampened (long gamma); the Friday after is usually choppy as positioning resets.',
      ),
      LearnLesson(
        id: 'option-liquidity',
        title: 'Liquidity: Spreads, Volume and Open Interest',
        summary:
            'An option you cannot get out of cleanly is a trap. Three numbers tell you whether a contract is easy to trade.',
        imageAssetPath: AssetPaths.learnOptionLiquidity,
        imageTitle: 'Reading the spread',
        bullets: <String>[
          'BID-ASK SPREAD: the gap between what buyers pay and sellers ask. On liquid names it is a few cents; on thin ones it can be 10%+ of the price.',
          'VOLUME: contracts traded today. Higher means more people are active right now.',
          'OPEN INTEREST: contracts that are still open. Higher means more people to trade with later.',
          'Rule of thumb: prefer spreads under about 5% of the option price, with open interest in the hundreds or more.',
          'Big names (SPY, QQQ, AAPL, NVDA) are usually very liquid. Far strikes and far dates are usually not.',
        ],
        body:
            'If an option is bid \$1.00 and asked \$1.20, buying at the ask and selling at the bid loses 20 cents - that is 17% gone with the stock not moving at all. Liquid contracts keep that cost tiny. Before you trade, look at the spread first, then volume and open interest. If any of them looks thin, move to a closer strike or a more common expiration.',
      ),
      LearnLesson(
        id: 'exercise-assignment',
        title: 'Exercise, Assignment and Expiration Day',
        summary:
            'What actually happens if you hold an option until it expires - and why most traders sell before that.',
        bullets: <String>[
          'Exercise: the option owner uses the right to buy (call) or sell (put) 100 shares at the strike.',
          'Most brokers automatically exercise options that are in the money at expiration, even by a penny.',
          'Automatic exercise of one call means buying 100 shares. Make sure you could afford that, or close the option first.',
          'Options that expire out of the money simply disappear - you lose what you paid.',
          'Selling the option before expiration captures its remaining value and avoids all of this.',
        ],
        body:
            "Buying an option gives you a right, not an obligation, so you are never forced to do anything before expiration. The danger is the last day: an in-the-money call held into the close can turn into 100 shares, a large position you may not want or be able to fund. Most retail traders close or roll before the final day. Check your broker's cutoff times - many stop accepting orders on expiring options before the 4 p.m. close.",
      ),
      LearnLesson(
        id: 'debit-spreads',
        title: 'Debit Spreads: Cheaper Direction Trades',
        summary:
            'Buy one option, sell a further one. You pay less, risk less, and cap your upside. A clean way to trade a direction call.',
        imageAssetPath: AssetPaths.learnDebitSpread,
        imageTitle: 'Call debit spread payoff',
        bullets: <String>[
          'Call debit spread (bullish): buy a call, sell a higher-strike call with the same expiration.',
          'Put debit spread (bearish): buy a put, sell a lower-strike put with the same expiration.',
          'Max loss = what you paid. Max gain = the width between strikes minus what you paid.',
          'The sold option cuts the cost and softens time decay and volatility drops.',
          'Best when you expect a move to a level, not a moonshot.',
        ],
        body:
            'Example: a stock is at \$100 and you expect UP. Buy the \$100 call for \$4.00 and sell the \$105 call for \$1.50. You pay \$2.50. If the stock finishes at \$105 or higher, the spread is worth \$5.00 - double your money. Below \$100, you lose the \$2.50. A plain call would have cost \$4.00 and needed a bigger move to do the same. Spreads have two legs, so always use a single spread order with a limit price.',
      ),
      LearnLesson(
        id: 'rolling-options',
        title: 'Rolling a Position',
        summary:
            'Rolling means closing one option and opening another - a later date, a different strike, or both - in one move.',
        bullets: <String>[
          'Roll OUT: same strike, later expiration. Buys more time when the move is slow.',
          'Roll UP (calls) or DOWN (puts): lock in some gain by moving the strike toward the new price.',
          'A roll is two trades. Each one pays the spread, so use a single roll order with a limit.',
          'Only roll if you would open the new position fresh today. Otherwise, close and move on.',
          'Rolling a losing trade again and again is just moving the stop.',
        ],
        body:
            'Rolling is a tool, not a rescue. A good roll: your Swing call is still open, the stock is grinding the right way, and your option is running out of days, so you roll out to give it room. A bad roll: the trade is wrong and you keep paying for more time hoping it comes back. Ask one question every time - if I had no position, would I buy this new option right now? If the answer is no, close it.',
      ),
    ],
  ),
  LearnSection(
    id: 'technicals',
    title: 'Setups & Technicals',
    subtitle: 'The patterns we trade, why they work, and how to spot them.',
    track: LearnTrack.technicals,
    lessons: <LearnLesson>[
      LearnLesson(
        id: 'ss-six-confirmations',
        title: 'SS Grade: The Six Confirmations',
        summary:
            'Understand every check on the SS scanner, why it matters, and what 6/6 actually means.',
        featured: true,
        bullets: <String>[
          'MARKET ALIGNMENT — Is the broad market moving in the same direction? UP: the market benchmark is above its regular-session open. DOWN: it is below its open. The pilot normally uses SPY as the market benchmark.',
          'EMA TREND — Exponential moving averages give more weight to recent prices. UP: the 9-period EMA is above the 21-period EMA and the stock closes above the 21 EMA. DOWN: the 9 EMA is below the 21 EMA and the stock closes below the 21 EMA. These are five-minute averages, not daily averages.',
          'RSI MOMENTUM — The 14-period Relative Strength Index measures the balance of recent gains and losses on a 0–100 scale. UP: RSI is at least 55. DOWN: RSI is at most 45. Readings between these thresholds confirm neither direction.',
          'RELATIVE VOLUME — Is there unusual participation? The current five-minute candle must have at least 1.5 times the average volume for the same five-minute slot across 20 prior valid observations. This check is identical for UP and DOWN. It measures activity, not direction.',
          'SECTOR STRENGTH — Compare the stock’s percentage move from its regular-session open with its assigned sector benchmark’s move from its own open. UP: the stock is outperforming its sector. DOWN: it is underperforming. A stock can outperform even when both are falling.',
          'OPENING RANGE — The first three five-minute candles (9:30–9:45 a.m. ET) define the session’s initial high and low. UP: a confirmed candle closes above the range high after the previous close was at or below it. DOWN: a confirmed candle closes below the range low after the previous close was at or above it. Simply staying outside the range is not a new breakout.',
        ],
        body:
            'SS is an intraday research grade, not a forecast of guaranteed success. Each stock card has separate UP and DOWN checklists. A green check means the condition was met; a red cross means it was not met; a gray dash means the data is unknown or stale. The same direction must earn all six confirmations on one eligible, closed five-minute candle. The other direction must not also qualify.\n\n'
            'Example (illustrative only): suppose a stock has UP market alignment, UP EMA trend, RSI 58, relative volume 1.7x, and stronger performance than its sector. That is 5/6. If it has not crossed the opening-range high on the current candle, it is still NO SS. If all six agree on an eligible candle, the card can show SS • UP. An equivalent six-check DOWN setup can show SS • DOWN.\n\n'
            'The opening range must be established, benchmark data must align with the candle, and required data must be available. The display does not treat missing, delayed, conflicting, closed-session or expired signals as active SS. A read expires after ten minutes. The live pilot is for research; six confirmations are not six independent probabilities, a win rate, a price target, or a recommendation to trade.',
      ),
      LearnLesson(
        id: 'support-resistance',
        title: 'Support & Resistance',
        summary:
            'Levels where price has reacted before tend to react again.',
        featured: true,
        imageAssetPath: AssetPaths.learnSupportResistance,
        imageTitle: 'Support & Resistance zones',
        bullets: <String>[
          'Support = where buyers showed up before.',
          'Resistance = where sellers showed up before.',
          'A level becomes stronger every time it holds.',
          'A broken level often flips role: old resistance becomes new support.',
        ],
      ),
      LearnLesson(
        id: 'support-bounce',
        title: 'Support Bounce',
        summary:
            'Buying the test of a strong support level, with confirmation.',
        imageAssetPath: AssetPaths.learnSupportBounce,
        imageTitle: 'Support bounce',
        bullets: <String>[
          'Wait for price to tag the level - dont front-run it.',
          'Look for a rejection candle (long lower wick, strong close).',
          'Volume should pick up on the bounce.',
          'Stop goes just below the support level.',
        ],
      ),
      LearnLesson(
        id: 'resistance-rejection',
        title: 'Resistance Rejection',
        summary:
            'The mirror of a support bounce - sellers defending overhead.',
        imageAssetPath: AssetPaths.learnResistanceRejection,
        imageTitle: 'Resistance rejection',
        bullets: <String>[
          'Look for price tagging a known resistance and stalling.',
          'A long upper wick with weak close is the tell.',
          'Often a short / put setup if downside structure agrees.',
          'Stop goes just above the rejected level.',
        ],
      ),
      LearnLesson(
        id: 'ema-stack',
        title: 'The 9 / 20 / 50 EMA Stack',
        summary:
            'When fast EMAs are above slow EMAs, the trend is up. Simple.',
        imageAssetPath: AssetPaths.learnEma,
        imageTitle: 'EMA stack',
        bullets: <String>[
          'Stacked up (9 > 20 > 50) is a clean uptrend.',
          'Stacked down (9 < 20 < 50) is a clean downtrend.',
          'Crosses are noisy - wait for confirmation.',
          'Trade with the stack, not against it.',
        ],
      ),
      LearnLesson(
        id: 'vwap-anchor',
        title: 'VWAP: The Institutional Anchor',
        summary:
            'Volume Weighted Average Price - where the big money is positioned.',
        imageAssetPath: AssetPaths.learnVwap,
        imageTitle: 'VWAP behavior',
        bullets: <String>[
          'Above VWAP = bullish bias for the session.',
          'Below VWAP = bearish bias for the session.',
          'Reclaims and rejections of VWAP are high-conviction levels.',
          'Pair with structure - never trade VWAP alone.',
        ],
      ),
      LearnLesson(
        id: 'bull-flag',
        title: 'The Bull Flag Setup',
        summary:
            'A strong move, a tight pause, then continuation. The Armory bread and butter.',
        featured: true,
        imageAssetPath: AssetPaths.learnBullFlag,
        imageTitle: 'Bull flag anatomy',
        bullets: <String>[
          'Look for a sharp upward move on volume.',
          'Wait for a tight, sideways or slightly down consolidation.',
          'Enter on the break of the flag high.',
          'Stop goes below the flag low.',
        ],
      ),
      LearnLesson(
        id: 'breakout',
        title: 'Breakouts',
        summary:
            'Price clearing a known level with conviction. Often the start of a new leg.',
        imageAssetPath: AssetPaths.learnBreakout,
        imageTitle: 'Breakout pattern',
        bullets: <String>[
          'Look for tight consolidation before the break.',
          'Volume should expand on the break - silent breakouts fail more.',
          'Enter on the close above the level, not the wick.',
          'Stop goes back inside the consolidation.',
        ],
      ),
      LearnLesson(
        id: 'breakdown',
        title: 'Breakdowns',
        summary: 'The bearish mirror of a breakout.',
        imageAssetPath: AssetPaths.learnBreakdown,
        imageTitle: 'Breakdown pattern',
        bullets: <String>[
          'Look for failed bounces inside a range.',
          'A close below support with volume is the trigger.',
          'Enter on the breakdown candle or the first weak retest.',
          'Stop goes back above the broken level.',
        ],
      ),
      LearnLesson(
        id: 'fake-breakout',
        title: 'Spotting a Fake Breakout',
        summary:
            'The trap that punishes impatient traders. Learn the tell.',
        imageAssetPath: AssetPaths.learnFakeBreakout,
        imageTitle: 'Fake breakout',
        bullets: <String>[
          'A break of resistance that immediately reverses back inside the range.',
          'Often accompanied by a long upper wick and a red close.',
          'The reversal back inside is itself a tradable short setup.',
          'This is why we wait for the close, not the wick.',
        ],
      ),
      LearnLesson(
        id: 'reversal',
        title: 'Reversal Setups',
        summary: 'Trading the change of trend when structure flips.',
        imageAssetPath: AssetPaths.learnReversal,
        imageTitle: 'Reversal anatomy',
        bullets: <String>[
          'Reversals require a clear prior trend to reverse FROM.',
          'Look for a higher low after a downtrend (or lower high after an uptrend).',
          'Volume divergence on the final push is a strong tell.',
          'Stop goes beyond the extreme of the prior trend.',
        ],
      ),
      LearnLesson(
        id: 'pullback-entry',
        title: 'The Pullback Entry',
        summary:
            'Buying a healthy dip inside a trend - the highest R:R setup we trade.',
        imageAssetPath: AssetPaths.learnPullbackEntry,
        imageTitle: 'Pullback entry',
        bullets: <String>[
          'Only trade pullbacks INSIDE a confirmed trend.',
          'Wait for a 38% / 50% / 61% retrace to a moving average or level.',
          'Enter on the first sign of trend resumption (bullish engulfing, hammer).',
          'Stop goes below the swing low of the pullback.',
        ],
      ),
      LearnLesson(
        id: 'range-break',
        title: 'Range Break',
        summary: 'Price escaping a tight range often runs hard.',
        imageAssetPath: AssetPaths.learnRangeBreak,
        imageTitle: 'Range break',
        bullets: <String>[
          'Ranges build energy - the longer the range, the bigger the move.',
          'Trade in the direction of the break, not the bounce.',
          'Use the range width as your initial target.',
          'A failed break often runs the same distance the other way.',
        ],
      ),
      LearnLesson(
        id: 'trend-continuation',
        title: 'Trend Continuation',
        summary: 'The trend is your friend until it bends. Ride it.',
        imageAssetPath: AssetPaths.learnTrendContinuation,
        imageTitle: 'Trend continuation',
        bullets: <String>[
          'Higher highs and higher lows = trend is intact.',
          'Each pullback to a moving average is an entry.',
          'Trail stops under each new higher low.',
          'Exit only when structure breaks, not on noise.',
        ],
      ),
      LearnLesson(
        id: 'rsi-macd',
        title: 'RSI and MACD in Plain English',
        summary:
            'Two of the most common momentum indicators. One measures how stretched a move is, the other whether momentum is speeding up or slowing down.',
        imageAssetPath: AssetPaths.learnRsiMacd,
        imageTitle: 'RSI and MACD',
        bullets: <String>[
          'RSI runs 0 to 100. Above 70 is often called overbought, below 30 oversold.',
          'In a strong uptrend RSI can stay above 70 for weeks. Overbought is not a sell signal by itself.',
          'Short RSI settings react fast. Our swing dip rule uses a 2-day RSI under 10 to spot a sharp pullback in an uptrend.',
          'MACD compares a fast and a slow moving average. Above its signal line = momentum building; below = fading.',
          'Divergence - price makes a new high while RSI or MACD does not - warns that the move is tiring.',
        ],
        body:
            'Indicators are summaries of price, not crystal balls. Use them to confirm what the chart already shows. A pullback to support with RSI deeply oversold in an uptrend is a stronger case than either one alone. A breakout with MACD rising is healthier than one where MACD is rolling over. If an indicator disagrees with price structure, trust price.',
      ),
      LearnLesson(
        id: 'relative-strength',
        title: 'Relative Strength vs SPY',
        summary:
            'The stocks that hold up when the market dips are usually the ones that lead when it rips. Comparing to SPY shows you which those are.',
        imageAssetPath: AssetPaths.learnRelativeStrength,
        imageTitle: 'Strong vs weak vs SPY',
        bullets: <String>[
          'Relative strength = how a stock is doing compared with SPY over the same period.',
          'SPY down 1% and the stock flat = strong. SPY up 1% and the stock flat = weak.',
          'UP calls work best in stocks that are stronger than SPY. DOWN calls work best in weaker ones.',
          'Our Day rule checks strength vs SPY as one of its signals before it calls.',
          'Leadership rotates. Recheck every week, not once a year.',
        ],
        body:
            'Big money does not buy everything at once. It piles into the names it likes most, and that shows up as a stock outperforming the index day after day. When you have a choice between two UP setups, take the one that has been stronger than SPY. When the market sells off, watch which names barely move - those are often next to break out when the selling stops.',
      ),
      LearnLesson(
        id: 'gaps',
        title: 'Gaps: Gap and Go vs Gap Fill',
        summary:
            "A gap is when a stock opens far from yesterday's close. Some gaps keep running, some get filled. The first 30 minutes usually tell you which.",
        imageAssetPath: AssetPaths.learnGaps,
        imageTitle: 'Gap and go vs gap fill',
        bullets: <String>[
          "Gap up: opens above yesterday's high. Gap down: opens below yesterday's low.",
          'GAP AND GO: price holds above the open and keeps going, usually on heavy volume and real news.',
          "GAP FILL: price drifts back to yesterday's close, closing the gap.",
          'If a gap up loses the opening price and VWAP, the gap fill becomes more likely.',
          'Our Day calls wait for the 10:00 ET bar for exactly this reason - the first 30 minutes sort the gaps out.',
        ],
        body:
            "Do not chase a gap in the first minutes. The open is when spreads are widest and moves are wildest. Let the first 30 minutes show you whether buyers are defending the gap. Holding above the open and VWAP on strong volume points to continuation. Failing back below both points to a fill. Yesterday's close is the natural target for a fill.",
      ),
      LearnLesson(
        id: 'multi-timeframe',
        title: 'Multiple Timeframes',
        summary:
            'The daily chart tells you the trend. A shorter chart tells you the timing. Trades work best when they agree.',
        imageAssetPath: AssetPaths.learnMultiTimeframe,
        imageTitle: 'Daily trend, intraday timing',
        bullets: <String>[
          'Use a higher timeframe for direction (daily) and a lower one for the entry (30 minute or hourly).',
          'Trade in the direction of the higher timeframe. Fighting the daily trend on a 5-minute chart is a coin flip at best.',
          'Our Swing calls require the stock and SPY to be above their 200-day average before calling UP.',
          'A Day DOWN call inside a daily uptrend is a pullback, not a new downtrend. Expect it to be shorter.',
          'When timeframes disagree, size smaller or wait.',
        ],
        body:
            'A stock can be in a clean daily uptrend and still have a rough afternoon. Both are true at once; they just answer different questions. Start every trade by asking what the daily chart says, then zoom in to find a clean entry in that direction. This is also why a Day card and a Swing card on the same ticker can point different ways without either being wrong.',
      ),
      LearnLesson(
        id: 'atr-stops',
        title: 'ATR: Stops That Fit the Stock',
        summary:
            'Every stock has a normal daily range. ATR measures it, so your stop fits the stock instead of being a random number.',
        imageAssetPath: AssetPaths.learnAtrStops,
        imageTitle: 'Stops sized to ATR',
        bullets: <String>[
          "ATR (Average True Range) = the average size of a day's move, in dollars, usually over 14 days.",
          'A \$2 stop on a stock with a \$6 ATR will get hit by normal noise. On a \$1 ATR stock it is wide.',
          'Common starting points: 1 ATR for swing stops, a fraction of ATR for day trades.',
          'Our grading uses ATR too: a Swing call needs a move of half an ATR to count as a hit.',
          'When ATR is high, size smaller so the dollar risk stays the same.',
        ],
        body:
            'Fixed-percentage stops ignore how a stock behaves. Tesla and Visa do not move the same amount in a day, so the same 2% stop means very different things. Look up the ATR, set the stop beyond normal noise, then work backward to the position size so the dollar loss is one you can take calmly. Bigger ATR means fewer shares or fewer contracts, not a tighter stop.',
      ),
    ],
  ),
  LearnSection(
    id: 'risk',
    title: 'Risk & Psychology',
    subtitle: 'The skill that decides whether you survive year two.',
    track: LearnTrack.risk,
    lessons: <LearnLesson>[
      LearnLesson(
        id: 'discipline',
        title: 'Discipline > Strategy',
        summary:
            'A great strategy you wont follow is worse than an average one you will.',
        featured: true,
        imageAssetPath: AssetPaths.learnDiscipline,
        imageTitle: 'Discipline first',
        bullets: <String>[
          'Decide the plan BEFORE entering - never after.',
          'If the setup doesnt match the playbook, dont take it.',
          'One trade is just data. Edge shows up over 30+ trades.',
          'The biggest losses come from breaking your own rules.',
        ],
      ),
      LearnLesson(
        id: 'position-sizing',
        title: 'Position Sizing',
        summary:
            'Pick the size before the trade so emotion never picks it for you.',
        imageAssetPath: AssetPaths.learnPositionSizing,
        imageTitle: 'Position sizing',
        bullets: <String>[
          'Risk a fixed percent of your account per trade (1-2% is standard).',
          'Position size = risk amount / (entry - stop).',
          'Smaller size in choppy markets, larger size in clean trends.',
          'Big positions feel great until they dont.',
        ],
      ),
      LearnLesson(
        id: 'stop-loss',
        title: 'Where to Put a Stop',
        summary:
            'Stops belong at the level that proves you are wrong, not at a round number.',
        bullets: <String>[
          'Put the stop just beyond structure (under support, over resistance).',
          'If the stop is too tight, the trade has no room to work.',
          'If the stop is too wide, the loss is too painful to take.',
          'Never move a stop further away. Ever.',
        ],
      ),
      LearnLesson(
        id: 'fomo',
        title: 'Beating FOMO',
        summary:
            'The chase costs more than the trade you miss ever would.',
        imageAssetPath: AssetPaths.learnFomo,
        imageTitle: 'FOMO trap',
        bullets: <String>[
          'If you missed the entry, the trade is over for you.',
          'The next setup is always closer than you think.',
          'Chasing means buying after the move is already paid for.',
          'The mistake of doing nothing is small. The mistake of chasing is big.',
        ],
      ),
      LearnLesson(
        id: 'overtrading',
        title: 'Overtrading',
        summary:
            'Most retail accounts die from too many trades, not too few.',
        imageAssetPath: AssetPaths.learnOvertrading,
        imageTitle: 'Overtrading',
        bullets: <String>[
          'More trades = more commissions, more spread, more variance.',
          'A profitable system might only signal 1-3 trades a day.',
          'If you cant articulate the setup, dont take the trade.',
          'Boredom is not a setup.',
        ],
      ),
      LearnLesson(
        id: 'earnings-risk',
        title: 'Earnings Risk',
        summary:
            'Holding options through earnings is a coin flip. The scanner avoids it for a reason.',
        bullets: <String>[
          'Earnings reports come quarterly and can move a stock 10-30% overnight.',
          'IV spikes before earnings (you pay a premium), then crashes after (you lose value).',
          'Even a great earnings beat can cause the stock to drop if guidance disappoints.',
          'Best practice: close positions before earnings, re-enter after the IV crush.',
        ],
        body:
            'The scanner calls direction only - it does not check the earnings calendar for you. Look up the earnings date before you take a call, and decide in advance whether you will hold through it.',
      ),
      LearnLesson(
        id: 'drawdown-recovery',
        title: 'Drawdown and Position Recovery',
        summary:
            'The math of losing trades is brutal. A 50% drawdown needs a 100% gain to recover.',
        bullets: <String>[
          'Lose 10% → need 11.1% to break even. Manageable.',
          'Lose 25% → need 33.3% to break even. Hard.',
          'Lose 50% → need 100% to break even. Years of work.',
          'This is why small position sizes and tight stops matter more than picking winners.',
        ],
        body:
            'Every trader who blows up an account does so the same way: oversized positions, no stops, hope. The asymmetry of drawdown math means the best traders are obsessed with not losing big, not with catching every move. Survive long enough and the winners compound. Take one catastrophic loss and you are starting over from a hole you may never climb out of.',
      ),
      LearnLesson(
        id: 'trade-journal',
        title: 'Why You Need a Journal',
        summary:
            'You will repeat any mistake you do not write down.',
        bullets: <String>[
          'Log entry, exit, size, and reason for every trade.',
          'Tag each trade with the setup type.',
          'Review weekly: which setups make money, which lose money.',
          'Cut the losing setups, double the winners.',
        ],
      ),
      LearnLesson(
        id: 'scaling-out',
        title: 'Scaling Out: Locking in Profits',
        summary:
            'Selling part of a position at the first target turns a "right but greedy" trade into a guaranteed win.',
        bullets: <String>[
          'Sell 33-50% at the first target (T1 = 1R). This pays for the risk on the rest.',
          'After scaling, move your stop to break-even. The remainder is now a free trade.',
          'Take another 25-33% at T2 (2R). Let the final piece run on a trailing stop.',
          'Best trades come from the runners — but only if you protect the core first.',
        ],
        body:
            'The hardest skill in trading isn\'t getting in. It\'s getting out. Every trader has stories of options that went +200%, then expired worthless. The fix isn\'t a smarter exit signal — it\'s a mechanical scale-out rule baked in BEFORE you enter. Decide: how many contracts come off at T1, T2, T3? Write it down before you enter. Follow the script. 1R is simply the distance from your entry to your stop - that distance is the trigger for your first partial exit.',
      ),
      LearnLesson(
        id: 'three-trade-plans',
        title: 'The Three Trade Plans',
        summary:
            'Every trade is one of three things. Knowing which one keeps you from blending strategies that shouldn\'t mix.',
        bullets: <String>[
          'CATALYST: a known event (earnings, FOMC, product launch) drives the move. Time-bounded.',
          'CONTINUATION: price is already trending and the setup says it will keep going. Stop is at the structure that defined the trend.',
          'MEAN REVERSION: price has overextended and is snapping back. Targets are at the moving average; stops are at the recent extreme.',
        ],
        body:
            'Most account-blow-up stories are someone trading a continuation playbook (chase strength, ride the breakout) on a mean-reversion setup (overextended into resistance), or vice versa. Boyce Armory alerts are tagged by setup kind — the "kind" field on the trade card (breakout, pullback, reversal, etc.) maps to one of these three plans. Match the plan to the setup BEFORE entry and you skip 80% of the mistakes new options traders make.',
      ),
      LearnLesson(
        id: 'tilt',
        title: 'Tilt: Recognizing the Death Spiral',
        summary:
            'Tilt is the moment emotion takes the controls. Recognize it in five seconds or you\'ll lose more than a single bad trade.',
        bullets: <String>[
          'Symptom 1: you take the next setup before reviewing the loss you just took.',
          'Symptom 2: position size creeps up to "make back" what you lost.',
          'Symptom 3: you start trading setups not in your playbook.',
          'Symptom 4: you\'re refreshing the chart every 30 seconds.',
        ],
        body:
            'Tilt isn\'t a character flaw. It\'s a neurological response to loss aversion and it happens to every trader, every level. The pros have a hard rule: after two consecutive losses OR a single loss bigger than 1.5R, you\'re done for the day. No exceptions. The single most expensive trade in your life will be the third revenge trade after two losses. Walk away — the market is open again tomorrow. The Boyce Armory shadow stats don\'t care if you trade today or not.',
      ),
      LearnLesson(
        id: 'small-accounts',
        title: 'Trading a Small Account',
        summary:
            'Under \$5,000, the math is different. Costs, sizing and rules matter more than finding the perfect setup.',
        bullets: <String>[
          'Risk a small fixed amount per trade - many traders use 1-2% of the account.',
          'On a small account, one oversized option trade can undo months of work.',
          'Spreads and fees take a bigger share of small trades. Stick to liquid names.',
          "The old \$25,000 pattern day trader rule was replaced by FINRA's new intraday margin standards in June 2026. Brokers phased the change in on their own schedules, so check how yours handles day trades now.",
          'Cash accounts still have to wait for trades to settle before reusing the money.',
          'Swing calls are often a better fit than Day calls: fewer trades, less cost, calmer entries.',
        ],
        body:
            'The goal with a small account is to survive long enough to get good. That means small, boring, repeatable risk. A \$3,000 account risking \$45 per trade can take thirty losing trades and still be in the game. The same account putting \$600 into one lottery-ticket option can be half gone by Friday. Build the habit first; the account grows with it.',
      ),
      LearnLesson(
        id: 'paper-trading',
        title: 'Paper Trading First',
        summary:
            'Practice with fake money on real calls. It costs nothing and shows you whether your plan works before your money is on the line.',
        bullets: <String>[
          'Most brokers offer a paper (simulated) account with live prices.',
          "Trade the scanner's calls in paper for at least a few weeks - aim for 20-30 trades.",
          'Write down entry, exit, size and the reason for each trade, exactly as if it were real.',
          'Paper fills are kinder than real ones. Assume real trades will fill a bit worse.',
          'Go live only when your paper results and your discipline both hold up.',
        ],
        body:
            'Paper trading will not teach you how a real loss feels, but it will teach you everything else: whether you follow your rules, whether your exits make sense, and whether your option choices fit the call windows. Treat it seriously. If you cannot follow the plan with fake money, real money will not make it easier. When you do go live, start smaller than your paper size.',
      ),
    ],
  ),
  LearnSection(
    id: 'execution',
    title: 'Using Boyce Armory',
    subtitle: 'How to use the scanner, the direction calls and the track record.',
    track: LearnTrack.execution,
    lessons: <LearnLesson>[
      LearnLesson(
        id: 'using-the-scanner',
        title: 'How to Use the Boyce Armory Scanner',
        summary:
            'Every ticker on the watchlist has a card that never disappears. The scanner tells you the direction. You decide whether and how to trade it.',
        featured: true,
        bullets: <String>[
          'Open the Scanner tab. Every watchlist ticker has a permanent card - nothing to search for.',
          'The trend read refreshes every 30 minutes during market hours, so the card can flip from bull to bear on a reversal.',
          'Day calls are made on the 10:00 ET bar, after the first 30 minutes of trading show their hand.',
          'Swing calls come from the daily chart: a dip in an uptrend, or a squeeze breaking out.',
          'Only a short list of the strongest rules sends a push. Everything else is still on the card and in the track record.',
          'No call on a ticker today is normal. The scanner only calls when its rules line up.',
        ],
        body:
            'The scanner is not a buy button. It is a filter that answers one question for each ticker: up or down, for today or for the next two weeks. That is deliberate - picking the option is where most of the risk lives, and that choice depends on your account, your timeframe and your risk. Use the card to know the direction, use the track record to know how much to trust that rule on that ticker, and use your own plan for the rest.',
      ),
      LearnLesson(
        id: 'direction-calls',
        title: 'UP or DOWN: What a Direction Call Means',
        summary:
            'A direction call says which way the stock should close at the end of its window. It is graded honestly - including the misses.',
        featured: true,
        bullets: <String>[
          'UP means the stock should close higher than the called-from price when the window ends. DOWN means lower.',
          "A Day call's window is today's close. A Swing call's window is 10 trading days.",
          'HIT: the stock closed the called way by more than a small threshold (a fraction of its normal daily move, called ATR).',
          'MISS: it closed the wrong way by more than that threshold.',
          'FLAT: it barely moved. Flat is not a win and not a loss - it is recorded so the hit rate stays honest.',
          'The call is about the close at the end of the window, not every wiggle in between.',
        ],
        body:
            "Why a threshold? A stock that closes up 2 cents did not really go up - that is noise. So a Day call needs a move of at least a tenth of the stock's normal daily range, and a Swing call needs half a day's range over the 10 days. That keeps lucky pennies from padding the record. The scanner also records the biggest move for the call and the biggest move against it during the window, which tells you how much heat a correct call can still put you through.",
      ),
      LearnLesson(
        id: 'day-vs-swing',
        title: 'Day vs Swing Calls',
        summary:
            "Same ticker, two clocks. Day calls end at today's close. Swing calls run 10 trading days. Pick the one that fits your schedule.",
        featured: true,
        imageAssetPath: AssetPaths.learnDayVsSwing,
        imageTitle: 'Day vs Swing at a glance',
        bullets: <String>[
          "DAY: made at 10:00 ET from the 30-minute chart. It needs heavy opening volume and three signals agreeing (VWAP, today's open, yesterday's close, strength vs SPY).",
          "DAY calls end at today's close. If you cannot watch the market during the day, skip them.",
          'SWING: made from the daily chart. Either a dip in a stock that is in an uptrend, or a tight squeeze breaking out.',
          'SWING calls run 10 trading days. Check once or twice a day.',
          'The two can disagree. A stock can be DOWN for today and still UP for the swing. They answer different questions.',
        ],
        body:
            'Most people should start with Swing. You do not need to be glued to the screen, a bad open does not decide the trade, and you have time to place a calm limit order. Day calls are for people who can watch the market from 10 a.m. to the close and are disciplined enough to be out by 4 p.m. If you trade options on a Day call, remember the option has to pay for itself in a single session.',
      ),
      LearnLesson(
        id: 'order-types',
        title: 'Order Types: Why You Always Use Limit Orders',
        summary:
            'The wrong order type silently costs you 2-5% on every trade. Limit orders fix it.',
        featured: true,
        bullets: <String>[
          'Market order: buy at whatever price someone will sell. Fast, but you pay the worst price on the book.',
          'Limit order: set the price you are willing to pay. Slower fills, but no surprises.',
          'On options, the bid-ask spread can be \$0.10-\$0.50 wide. A market order pays the full spread instantly.',
          'Use limit orders at the midpoint. If it does not fill in 30 seconds, walk it up a penny at a time.',
        ],
        body:
            'This is the single biggest hidden cost in retail options trading. A \$2.00 / \$2.20 option (\$0.20 spread) bought with a market order costs you \$0.20 per contract right at entry - that is a 10% loss before the trade has moved. The same trade with a limit at \$2.10 (the midpoint) often fills in seconds and saves you that 10%. Over a year of trades, the difference between using limits and using markets can be the entire difference between profitable and unprofitable. Always. Use. Limits.',
      ),
      LearnLesson(
        id: 'pre-market-checklist',
        title: 'Pre-Market Checklist',
        summary:
            'The 5 minutes before market open decide how the next 4 hours go.',
        bullets: <String>[
          'Open the app at 9:25 ET. Check Market Pulse: SPY, QQQ, VIX direction.',
          'Read the top headlines on the news ticker. Earnings? Fed? Geopolitics?',
          'Scan the watchlist - any positions from yesterday near your stop or target?',
          'Set a daily loss limit. If you hit it, the day is over. No exceptions.',
        ],
        body:
            'Pre-market is the cheapest time you spend on trading because no money is moving yet. Skip it and you walk into chaos blind. Two minutes of context now saves you from being on the wrong side of a 1% SPY gap. The discipline of doing the same 4 things every morning is itself an edge.',
      ),
      LearnLesson(
        id: 'power-hour',
        title: 'Power Hour Playbook',
        summary:
            'The last hour (3:00-4:00 ET) is the second most active window of the day.',
        bullets: <String>[
          'Volume picks up as institutional traders close positions.',
          'Breakouts that hold past 3:30 ET often run into the close.',
          'Failed breakouts in power hour tend to flush hard - good for shorts.',
        ],
        body:
            'Power hour is where the day s thesis gets confirmed or rejected. If SPY is up 1% all day and starts giving it back at 3:00, that tells you something about tomorrow - useful context for managing existing swing positions, not just for the closing bell.',
      ),
      LearnLesson(
        id: 'using-snooze',
        title: 'Snooze: Silence Everything for a Window',
        summary:
            'One tap to mute every push when you need focus — without rewriting all your prefs.',
        bullets: <String>[
          'Settings → Notifications → Snooze card has three chips: 1 hour, 8 hours, Until 8am.',
          'Tap a chip and EVERY push (scanner, hot, chat broadcasts, @mentions, premarket, recap, announcements) is suppressed until the timer expires.',
          'Snooze beats quiet-hours bypass. Even "truly emergent" admin pushes wait until snooze expires.',
          'When snooze is active, a gold strip appears on Home (and on Hot Trades and Scanner) showing "Notifications snoozed until 14:30 · 1h 12m left".',
          'Tap the strip from anywhere to jump back to Settings and extend or cancel.',
          'Cancel mid-window: open Settings → tap Cancel in the snooze card. Pushes resume immediately on the next fan-out.',
          'Snooze auto-clears when the timer hits zero — no manual cleanup needed.',
          'Your individual channel toggles, advanced filters, quiet hours, and per-room chat mutes are NOT touched. When snooze expires, your prefs are exactly how you left them.',
        ],
        body:
            'Snooze is the right tool when you need silence for a defined window — a meeting, a workout, deep focus on one trade. The mistake people make is to toggle every channel off individually, then forget which ones were on when they come back.\n\nSnooze keeps your prefs intact. You set a timer; everything goes quiet; the timer expires; pushes resume exactly as configured. There is no "undo my snooze and figure out what I had before" problem.\n\nThe gold indicator on Home is intentional. The cost of a missed quiet-hours window is at most one missed alert; the cost of forgetting you snoozed for 8 hours and then wondering why the app feels broken is much higher. Tap the indicator to extend (chips stay live while snoozed) or to cancel.\n\nA note on overlapping windows. If you have quiet hours 22:00-06:00 AND you snooze for 8 hours starting at 14:00, the snooze wins until 22:00 — at which point quiet hours take over. Pushes resume at 06:00. You do not need to do math here; the queue handles overlap and you will never get a push during either window.\n\nFinally, snooze is per-user, not per-device. Snoozing on your phone snoozes your iPad too. The user doc syncs across all your sessions on the next snapshot.',
      ),
      LearnLesson(
        id: 'using-the-chat',
        title: 'Using the Chat: Mentions, Mute, Search',
        summary:
            'Tag people, quiet rooms you do not need right now, and find old posts fast.',
        bullets: <String>[
          'Type @ to summon the user picker — pick a name and the message will buzz that person\'s phone.',
          'Admins can use @everyone to push to the whole roster. Regular users\' @everyone is silently dropped server-side.',
          'Each room tile on Chat home shows a gold unread count when there are messages newer than the last time you opened it.',
          'The Chat tab in the bottom nav shows a rollup badge — total unread across every room — so you do not have to open Chat to know something is waiting.',
          'Tap the bell icon in any room\'s AppBar to mute. Muted rooms still receive messages and still appear in the list — they just stop buzzing your phone and stop firing the badge.',
          'Tap the magnifier in any room\'s AppBar to filter the last ~100 messages by text or sender. Useful when you remember "X said something about NVDA" but cannot find it.',
          'On Chat home, when at least one room has unread messages, a gold strip appears with "Mark all read" — clears every badge in one tap.',
          'Settings → Notifications → "Chat broadcasts + @mentions" is the master kill switch for ALL chat-driven pushes. Mute that and you go silent across every room until you flip it back.',
        ],
        body:
            'Chat is meant to be useful, not noisy. The mute-per-room toggle is the most underrated tool in there — if you are deep in a trade and do not want ADMIN BUYS screenshots buzzing for the next 30 minutes, mute the room. The unread badge still shows, so you can catch up at your pace.\n\n@mentions are the opposite — they explicitly cut through. If someone tags you specifically, you get a push titled "@Sender mentioned you" even if the room itself is busy. Admins can broadcast @everyone, which fires a separate push to every active phone (still subject to each user\'s mute settings).\n\nThe search sheet is room-scoped on purpose. It only filters messages currently streamed into the room — meaning the last ~100 — but those load as soon as you open the room, so search is instant. For older history, scroll the room.\n\nFinally, a note on the badge counts. They are capped at 99 client-side so the chip stays readable. If you see 99+ for a long time, that just means real activity — not a stuck counter. Tap "Mark all read" or open each room to clear.',
      ),
      LearnLesson(
        id: 'reading-track-record',
        title: 'Reading the Track Record',
        summary:
            'Every call the scanner makes is graded and kept, misses included. Here is how to read it without fooling yourself.',
        imageAssetPath: AssetPaths.learnTrackRecord,
        imageTitle: 'Hit rate vs baseline',
        bullets: <String>[
          'HIT RATE: share of graded calls that went the called way.',
          'BASELINE: what you would get by always guessing UP (or DOWN). Day calls have a baseline around 42%; swing UP calls around 49%.',
          'A rule only has an edge if it beats its baseline. 55% sounds good; it is only good if the baseline is lower.',
          'MOVE FOR / AGAINST: the average best move in the called direction and the average worst move against it.',
          'Under 30 graded calls, the verdict says "Collecting". That is not modesty - small samples lie.',
        ],
        body:
            'A coin flipped ten times can easily land heads seven times. That is why the app will not call a rule good until it has at least 30 graded calls. Compare every hit rate to its baseline, not to 50%. And read the move sizes: if the average move against you is bigger than the average move for you, a high hit rate can still lose money once you add option decay and spreads.',
      ),
      LearnLesson(
        id: 'direction-to-trade',
        title: 'Turning a Direction Call Into a Trade',
        summary:
            'The scanner gives you the direction and the window. You choose the vehicle, the size and the exit. Here is a simple framework.',
        imageAssetPath: AssetPaths.learnDirectionToTrade,
        imageTitle: 'From call to trade',
        bullets: <String>[
          'Match the vehicle to the window: shares work for any call; options need enough time to survive the window.',
          'For a Swing call (10 trading days), pick an expiration well past the window so time decay does not eat the move.',
          'For a Day call, the trade has to work today. Short-dated options decay fastest - size smaller.',
          'Higher delta (in or near the money) tracks the stock more closely. Cheap far out-of-the-money options need a big move.',
          'Decide your stop before you enter: a price where you are wrong, or a maximum dollar loss.',
          'Use limit orders. Wide option spreads can cost you before the stock moves at all.',
        ],
        body:
            'This is education, not advice for your account. The idea is simple: the direction call answers which way, the window answers how long, and the option you choose has to fit both. A correct UP call that takes 8 days to play out will still lose money in a 3-day option if the stock waits until day 4. Give the trade more time than the window, keep size small enough that a miss is boring, and write the exit down before you enter.',
      ),
      LearnLesson(
        id: 'when-card-flips',
        title: 'When the Card Flips',
        summary:
            'The trend read updates every 30 minutes. Sometimes a bull card turns bear while you are in a trade. Here is what that does and does not mean.',
        bullets: <String>[
          'The artwork shows the current trend read. The direction call is fixed at the moment it was made.',
          'A flip does not cancel an open call. The call is still graded at the end of its window.',
          'A flip is information: momentum turned. Check whether price has reached your stop.',
          'Do not flip your position just because the card flipped. That is how one loss becomes two.',
          'If a flip keeps happening on a ticker, the stock is chopping. Chop is where direction trades bleed.',
        ],
        body:
            'Think of the card art as the weather and the call as your flight plan. A storm rolling in is worth knowing about, but you do not abandon the plan on every cloud. Your stop is the line that decides. If price is fine and the card flipped, you may tighten your stop. If price has hit your stop, you are out regardless of what the card says.',
      ),
    ],
  ),
];
