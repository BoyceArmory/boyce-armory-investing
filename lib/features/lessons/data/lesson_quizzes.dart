// A 3-question check for every lesson, keyed by lesson id.
// Passing (2 of 3) marks the lesson complete.
import 'lesson_models.dart';

const Map<String, List<LessonQuizQuestion>> lessonQuizzes =
    <String, List<LessonQuizQuestion>>{
  'ss-six-confirmations': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'The market is above its open, EMA 9 is above EMA 21, price closes above EMA 21, and RSI is 58. Which checks are confirmed for UP?',
      options: <String>[
        'Market alignment, EMA trend and RSI momentum',
        'All six checks',
        'Relative volume and opening range only',
      ],
      correctIndex: 0,
      explanation: 'These are the first three UP conditions. Relative volume, sector strength and opening-range breakout must be evaluated separately.',
    ),
    LessonQuizQuestion(
      prompt: 'A stock has 1.7x relative volume and rises 0.4% from its open while its sector rises 0.8%. What does this mean for UP?',
      options: <String>[
        'Both checks pass',
        'Volume passes, but sector strength does not',
        'Neither check passes',
      ],
      correctIndex: 1,
      explanation: '1.7x is above the 1.5x volume threshold. The stock is rising but is underperforming its sector, so the UP relative-strength check fails.',
    ),
    LessonQuizQuestion(
      prompt: 'Five UP checks pass, but the current candle does not newly cross the opening-range high. What grade appears?',
      options: <String>[
        'SS UP, because five checks are enough',
        'SS DOWN',
        'NO SS; all six must agree on an eligible confirmed candle',
      ],
      correctIndex: 2,
      explanation: 'The strict SS grade requires the opening-range breakout plus the other five checks in one direction. A stale or incomplete read cannot qualify.',
    ),
  ],
  'how-to-read-alerts': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'The card shows the green bull artwork. What does that tell you?',
      options: <String>[
        'The last call was a hit',
        'The trend read is up right now',
        'An option was picked for you',
      ],
      correctIndex: 1,
      explanation: 'The artwork is the current trend read: green bull for up, red bear for down.',
    ),
    LessonQuizQuestion(
      prompt: 'What does "Called from" mean on the call box?',
      options: <String>[
        'The stock price when the call was made',
        'The price target',
        'Your stop price',
      ],
      correctIndex: 0,
      explanation: 'Every result is measured from the price at the moment of the call.',
    ),
    LessonQuizQuestion(
      prompt: 'The stock is already far past the called-from price when you see the card. What is the risk?',
      options: <String>[
        'Nothing, the call is still open',
        'The call is cancelled',
        'You are late, and a late entry can lose even if the call is right',
      ],
      correctIndex: 2,
      explanation: 'A correct call can still lose money if you enter after most of the move.',
    ),
  ],
  'how-markets-work': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What is the bid?',
      options: <String>[
        "Yesterday's close",
        'What a buyer will pay right now',
        'What a seller will accept',
      ],
      correctIndex: 1,
      explanation: 'Bid = buyers, ask = sellers.',
    ),
    LessonQuizQuestion(
      prompt: 'A tighter spread between bid and ask is...',
      options: <String>[
        'Unrelated to cost',
        'Worse for you',
        'Better for you',
      ],
      correctIndex: 2,
      explanation: 'A tight spread means you lose less getting in and out.',
    ),
    LessonQuizQuestion(
      prompt: 'What does volume measure?',
      options: <String>[
        'How many buyers are waiting',
        'How many shares changed hands',
        'How far price moved',
      ],
      correctIndex: 1,
      explanation: 'Volume is the number of shares actually traded.',
    ),
  ],
  'volume-basics': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Which up move is healthier?',
      options: <String>[
        'They are the same',
        'Up on very light volume',
        'Up on heavy volume',
      ],
      correctIndex: 2,
      explanation: 'Heavy volume means real participation behind the move.',
    ),
    LessonQuizQuestion(
      prompt: 'What do you compare current volume against?',
      options: <String>[
        'The recent average, like the 20-bar average',
        'The all-time high volume',
        "SPY's volume",
      ],
      correctIndex: 0,
      explanation: 'Volume is only high or low relative to what is normal for that stock.',
    ),
    LessonQuizQuestion(
      prompt: 'A reversal candle on above-average volume...',
      options: <String>[
        'Means less',
        'Means nothing',
        'Means more than one on light volume',
      ],
      correctIndex: 2,
      explanation: 'Volume confirms that the reversal had real buyers or sellers.',
    ),
  ],
  'reading-spy-qqq-vix': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What does QQQ track?',
      options: <String>[
        'Small caps',
        'The Dow 30',
        'The Nasdaq 100 - tech and growth',
      ],
      correctIndex: 2,
      explanation: 'SPY is the S&P 500; QQQ is the Nasdaq 100.',
    ),
    LessonQuizQuestion(
      prompt: 'VIX above 20 usually means...',
      options: <String>[
        'Fear and choppy markets',
        'Calm, trending markets',
        'Low option prices',
      ],
      correctIndex: 0,
      explanation: 'A high VIX means the market expects big, messy moves.',
    ),
    LessonQuizQuestion(
      prompt: 'When SPY and QQQ both trend up, UP calls usually...',
      options: <String>[
        'Work more easily',
        'Are unaffected',
        'Fail more often',
      ],
      correctIndex: 0,
      explanation: 'Most stocks move with the broad market.',
    ),
  ],
  'sector-rotation': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Utilities and staples leading the market usually means...',
      options: <String>[
        'A breakout in tech',
        'Risk-off',
        'Risk-on',
      ],
      correctIndex: 1,
      explanation: 'Defensive sectors lead when money is cautious.',
    ),
    LessonQuizQuestion(
      prompt: 'Which side should you trade with?',
      options: <String>[
        'The leading sector',
        'Whichever is cheapest',
        'The lagging sector',
      ],
      correctIndex: 0,
      explanation: "Trading with leadership puts the market's flow behind you.",
    ),
    LessonQuizQuestion(
      prompt: "Where can you see today's rotation in the app?",
      options: <String>[
        'The sector heatmap on Home',
        'The Chat tab',
        'Settings',
      ],
      correctIndex: 0,
      explanation: 'The Home heatmap shows which sectors lead right now.',
    ),
  ],
  'calls-vs-puts': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A call gives you the right to...',
      options: <String>[
        'Sell at the strike',
        'Short the stock',
        'Buy at the strike',
      ],
      correctIndex: 2,
      explanation: 'Calls = right to buy. Puts = right to sell.',
    ),
    LessonQuizQuestion(
      prompt: 'Which fits a DOWN direction call?',
      options: <String>[
        'Either one equally',
        'A call',
        'A put',
      ],
      correctIndex: 2,
      explanation: 'Puts gain when the stock falls.',
    ),
    LessonQuizQuestion(
      prompt: 'Do you have to hold an option to expiration?',
      options: <String>[
        'Yes, always',
        'No, you can sell anytime the market is open',
        'Only puts can be sold early',
      ],
      correctIndex: 1,
      explanation: 'Most traders sell before expiration.',
    ),
  ],
  'strikes-and-expiration': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'An out-of-the-money option is...',
      options: <String>[
        'Already profitable',
        'Cheap, but needs a real move to pay',
        'The safest choice',
      ],
      correctIndex: 1,
      explanation: 'OTM options are cheap because they need the stock to move to the strike.',
    ),
    LessonQuizQuestion(
      prompt: 'Shorter expiration means...',
      options: <String>[
        'No time decay',
        'Slower time decay',
        'Faster time decay',
      ],
      correctIndex: 2,
      explanation: 'Decay speeds up as expiration gets closer.',
    ),
    LessonQuizQuestion(
      prompt: 'An in-the-money option behaves...',
      options: <String>[
        'More like the stock',
        'Opposite to the stock',
        'Like a lottery ticket',
      ],
      correctIndex: 0,
      explanation: 'High delta makes it track the stock closely.',
    ),
  ],
  'option-pricing-basics': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: "Which three things drive an option's price?",
      options: <String>[
        'Strike, broker and fees',
        'Direction, time and volatility',
        'Volume, news and sector',
      ],
      correctIndex: 1,
      explanation: 'Delta, theta and vega.',
    ),
    LessonQuizQuestion(
      prompt: 'You were right on direction but volatility dropped. What can happen?',
      options: <String>[
        'The option expires early',
        'You can still lose money',
        'You always profit',
      ],
      correctIndex: 1,
      explanation: 'Falling volatility shrinks option prices.',
    ),
    LessonQuizQuestion(
      prompt: 'Theta measures...',
      options: <String>[
        'Sensitivity to volatility',
        'Value lost each day to time',
        'Sensitivity to price',
      ],
      correctIndex: 1,
      explanation: 'Theta is time decay.',
    ),
  ],
  'the-greeks': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A 0.50 delta call gains about how much if the stock rises \$1?',
      options: <String>[
        '\$0.05',
        '\$1.00',
        '\$0.50',
      ],
      correctIndex: 2,
      explanation: "Delta is the option's move per \$1 in the stock.",
    ),
    LessonQuizQuestion(
      prompt: 'Gamma is largest...',
      options: <String>[
        'Only on puts',
        'Far out of the money',
        'Near the strike',
      ],
      correctIndex: 2,
      explanation: 'Delta changes fastest when the stock is near the strike.',
    ),
    LessonQuizQuestion(
      prompt: 'Theta is highest...',
      options: <String>[
        'Close to expiration',
        'Far from expiration',
        'On LEAPs',
      ],
      correctIndex: 0,
      explanation: 'Time decay accelerates in the final weeks.',
    ),
  ],
  'implied-volatility': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'High IV means options are...',
      options: <String>[
        'Expensive',
        'Unaffected',
        'Cheap',
      ],
      correctIndex: 0,
      explanation: 'High IV = the market expects big moves, so premiums rise.',
    ),
    LessonQuizQuestion(
      prompt: 'What is IV crush?',
      options: <String>[
        'A stock crashing',
        'IV collapsing right after an event like earnings',
        'A broker halting trading',
      ],
      correctIndex: 1,
      explanation: 'IV pumps into earnings and drops once results are out.',
    ),
    LessonQuizQuestion(
      prompt: 'Buying options right before earnings often...',
      options: <String>[
        'Has no extra risk',
        'Loses even when you are right on direction',
        'Always wins',
      ],
      correctIndex: 1,
      explanation: 'The IV crush can outweigh the move.',
    ),
  ],
  'why-leaps': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A LEAP is an option with about how long to expiration?',
      options: <String>[
        'One day',
        '1 week',
        '6 months or more',
      ],
      correctIndex: 2,
      explanation: 'LEAPs are long-dated options.',
    ),
    LessonQuizQuestion(
      prompt: 'Why is theta less of a problem on LEAPs?',
      options: <String>[
        'Decay is slow far from expiration',
        'LEAPs have no theta',
        'Brokers refund decay',
      ],
      correctIndex: 0,
      explanation: 'Most decay happens near expiration.',
    ),
    LessonQuizQuestion(
      prompt: 'The trade-off of a LEAP vs a short-dated option is...',
      options: <String>[
        'More leverage, less time',
        'No trade-off',
        'Less leverage, more time to be right',
      ],
      correctIndex: 2,
      explanation: 'You pay more for time and give up some leverage.',
    ),
  ],
  'iv-rank-vs-percentile': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'IV Rank shows...',
      options: <String>[
        'The share of days with lower IV',
        "Tomorrow's IV",
        "Where today's IV sits between its 52-week low and high",
      ],
      correctIndex: 2,
      explanation: 'Rank is a simple scale from the yearly low to high.',
    ),
    LessonQuizQuestion(
      prompt: 'For BUYING options, you generally prefer IV rank and percentile that are...',
      options: <String>[
        'High',
        'Low',
        'Exactly 50',
      ],
      correctIndex: 1,
      explanation: 'Low IV means cheaper premium.',
    ),
    LessonQuizQuestion(
      prompt: 'One huge spike in an otherwise calm year makes IV rank...',
      options: <String>[
        'Misleading, so check percentile too',
        'Zero',
        'Always accurate',
      ],
      correctIndex: 0,
      explanation: 'Percentile accounts for how often IV was lower.',
    ),
  ],
  'gamma-exposure': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'When dealers are short gamma, moves tend to be...',
      options: <String>[
        'Dampened',
        'Unaffected',
        'Amplified',
      ],
      correctIndex: 2,
      explanation: 'They buy as price rises and sell as it falls.',
    ),
    LessonQuizQuestion(
      prompt: 'When dealers are long gamma, moves tend to be...',
      options: <String>[
        'Reversed',
        'Amplified',
        'Dampened',
      ],
      correctIndex: 2,
      explanation: 'They sell strength and buy weakness.',
    ),
    LessonQuizQuestion(
      prompt: 'Why does dealer positioning matter?',
      options: <String>[
        'It decides earnings dates',
        'It hints whether a breakout will run or chop',
        'It sets the strike prices',
      ],
      correctIndex: 1,
      explanation: 'Hedging flows can push or hold price.',
    ),
  ],
  'option-liquidity': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'An option is bid \$1.00 and asked \$1.20. What does a round trip at those prices cost you?',
      options: <String>[
        'Nothing',
        '20 cents - about 17%',
        '\$1.20',
      ],
      correctIndex: 1,
      explanation: 'You buy at the ask and sell at the bid.',
    ),
    LessonQuizQuestion(
      prompt: 'Open interest is...',
      options: <String>[
        'Contracts traded today',
        'Contracts still open',
        'The strike price',
      ],
      correctIndex: 1,
      explanation: 'Volume is today; open interest is everything still open.',
    ),
    LessonQuizQuestion(
      prompt: 'If a contract looks thin, you should...',
      options: <String>[
        'Use a market order',
        'Buy more',
        'Move to a closer strike or a more common expiration',
      ],
      correctIndex: 2,
      explanation: 'Liquid contracts cost less to trade.',
    ),
  ],
  'exercise-assignment': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'An in-the-money call is held to expiration. Most brokers will...',
      options: <String>[
        'Exercise it automatically into 100 shares',
        'Let it expire worthless',
        'Cancel it',
      ],
      correctIndex: 0,
      explanation: 'Auto-exercise usually applies even a penny in the money.',
    ),
    LessonQuizQuestion(
      prompt: 'An option expires out of the money. What happens?',
      options: <String>[
        'You get your money back',
        'It disappears and you lose what you paid',
        'It becomes shares',
      ],
      correctIndex: 1,
      explanation: 'OTM options expire worthless.',
    ),
    LessonQuizQuestion(
      prompt: 'How do most traders avoid expiration surprises?',
      options: <String>[
        'Ignore it',
        'Hold to the final second',
        'Sell or roll before the last day',
      ],
      correctIndex: 2,
      explanation: 'Closing captures remaining value.',
    ),
  ],
  'debit-spreads': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A call debit spread is...',
      options: <String>[
        'Buy a put, sell a call',
        'Buy two calls',
        'Buy a call, sell a higher-strike call',
      ],
      correctIndex: 2,
      explanation: 'Same expiration, two strikes.',
    ),
    LessonQuizQuestion(
      prompt: 'The maximum loss on a debit spread is...',
      options: <String>[
        'The width of the strikes',
        'Unlimited',
        'What you paid',
      ],
      correctIndex: 2,
      explanation: 'You can never lose more than the debit.',
    ),
    LessonQuizQuestion(
      prompt: 'A debit spread works best when you expect...',
      options: <String>[
        'A huge moonshot',
        'A move to a level',
        'No move',
      ],
      correctIndex: 1,
      explanation: 'Your upside is capped at the short strike.',
    ),
  ],
  'rolling-options': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Rolling OUT means...',
      options: <String>[
        'Same strike, later expiration',
        'A new ticker',
        'Closing for good',
      ],
      correctIndex: 0,
      explanation: 'It buys more time.',
    ),
    LessonQuizQuestion(
      prompt: 'The test before any roll is...',
      options: <String>[
        'Did the chat say so?',
        'Is it cheaper?',
        'Would I open this new position fresh today?',
      ],
      correctIndex: 2,
      explanation: 'If not, close instead.',
    ),
    LessonQuizQuestion(
      prompt: 'Rolling a losing trade over and over is like...',
      options: <String>[
        'Paper trading',
        'Moving your stop further away',
        'Taking profit',
      ],
      correctIndex: 1,
      explanation: 'It delays the loss and adds cost.',
    ),
  ],
  'support-resistance': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Support is where...',
      options: <String>[
        'Volume was lowest',
        'Sellers showed up before',
        'Buyers showed up before',
      ],
      correctIndex: 2,
      explanation: 'Support is a floor made by past buying.',
    ),
    LessonQuizQuestion(
      prompt: 'A level gets stronger when...',
      options: <String>[
        'Volume dries up',
        'It holds again and again',
        'It breaks',
      ],
      correctIndex: 1,
      explanation: 'Each hold proves the level matters.',
    ),
    LessonQuizQuestion(
      prompt: 'After resistance breaks, it often becomes...',
      options: <String>[
        'Stronger resistance',
        'New support',
        'Irrelevant',
      ],
      correctIndex: 1,
      explanation: 'Broken levels often flip roles.',
    ),
  ],
  'support-bounce': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Before entering a support bounce, you should...',
      options: <String>[
        'Buy before it reaches support',
        'Buy after any red candle',
        'Wait for price to tag the level and show a rejection candle',
      ],
      correctIndex: 2,
      explanation: 'Do not front-run the level.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        'Just above support',
        "At yesterday's high",
        'Just below support',
      ],
      correctIndex: 2,
      explanation: 'If support breaks, the idea is wrong.',
    ),
    LessonQuizQuestion(
      prompt: 'What should volume do on the bounce?',
      options: <String>[
        'It does not matter',
        'Pick up',
        'Drop to nothing',
      ],
      correctIndex: 1,
      explanation: 'Rising volume shows buyers stepping in.',
    ),
  ],
  'resistance-rejection': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'The classic tell of a rejection is...',
      options: <String>[
        'A long upper wick and weak close',
        'A gap up',
        'A long lower wick and strong close',
      ],
      correctIndex: 0,
      explanation: 'Sellers pushed price back down from the level.',
    ),
    LessonQuizQuestion(
      prompt: 'A resistance rejection most often lines up with...',
      options: <String>[
        'A DOWN / put idea',
        'No trade at all',
        'An UP / call idea',
      ],
      correctIndex: 0,
      explanation: 'It is a bearish setup when the structure agrees.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        'Just below it',
        "At the day's low",
        'Just above the rejected level',
      ],
      correctIndex: 2,
      explanation: 'If price reclaims the level, the rejection failed.',
    ),
  ],
  'ema-stack': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: '9 > 20 > 50 EMA means...',
      options: <String>[
        'A clean downtrend',
        'No trend',
        'A clean uptrend',
      ],
      correctIndex: 2,
      explanation: 'Short averages above long averages = up.',
    ),
    LessonQuizQuestion(
      prompt: 'EMA crosses are...',
      options: <String>[
        'Only useful on weekly charts',
        'Noisy, so wait for confirmation',
        'Always reliable',
      ],
      correctIndex: 1,
      explanation: 'Crosses whipsaw often in chop.',
    ),
    LessonQuizQuestion(
      prompt: 'The main rule of the stack is...',
      options: <String>[
        'Trade with it, not against it',
        'Ignore it on daily charts',
        'Fade it',
      ],
      correctIndex: 0,
      explanation: 'The stack shows the trend direction.',
    ),
  ],
  'vwap-anchor': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Price above VWAP gives the session a...',
      options: <String>[
        'Bearish bias',
        'Neutral bias',
        'Bullish bias',
      ],
      correctIndex: 2,
      explanation: 'Above VWAP means buyers are in control on average.',
    ),
    LessonQuizQuestion(
      prompt: 'Should you trade VWAP alone?',
      options: <String>[
        'Only on Fridays',
        'No, pair it with structure',
        'Yes, it is enough',
      ],
      correctIndex: 1,
      explanation: 'VWAP is one input, not a system.',
    ),
    LessonQuizQuestion(
      prompt: 'Our Day calls use VWAP as...',
      options: <String>[
        'The only signal',
        'One of the signals that must agree',
        'The price target',
      ],
      correctIndex: 1,
      explanation: 'Three signals, including VWAP, have to agree.',
    ),
  ],
  'bull-flag': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A bull flag starts with...',
      options: <String>[
        'A gap down',
        'A slow drift down',
        'A sharp up move on volume',
      ],
      correctIndex: 2,
      explanation: 'The pole comes first, then the flag.',
    ),
    LessonQuizQuestion(
      prompt: 'Where is the entry?',
      options: <String>[
        'The top of the pole',
        'The flag low',
        'A break of the flag high',
      ],
      correctIndex: 2,
      explanation: 'You enter when the consolidation resolves up.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        'Above the flag high',
        "At the pole's start",
        'Below the flag low',
      ],
      correctIndex: 2,
      explanation: 'Losing the flag low breaks the pattern.',
    ),
  ],
  'breakout': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Breakouts with no volume expansion...',
      options: <String>[
        'Fail more often',
        'Succeed more often',
        'Are the best kind',
      ],
      correctIndex: 0,
      explanation: 'Volume confirms the break is real.',
    ),
    LessonQuizQuestion(
      prompt: 'You enter on...',
      options: <String>[
        'A close above the level',
        'The first wick above it',
        'A close below it',
      ],
      correctIndex: 0,
      explanation: 'Wicks fake out; closes confirm.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        'Far below the range',
        'There is no stop',
        'Back inside the consolidation',
      ],
      correctIndex: 2,
      explanation: 'Falling back inside means the break failed.',
    ),
  ],
  'breakdown': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'The trigger for a breakdown is...',
      options: <String>[
        'A close below support with volume',
        'A wick below support',
        'A green candle',
      ],
      correctIndex: 0,
      explanation: 'A close with volume confirms sellers won.',
    ),
    LessonQuizQuestion(
      prompt: 'A breakdown fits which direction call?',
      options: <String>[
        'Neither',
        'UP',
        'DOWN',
      ],
      correctIndex: 2,
      explanation: 'Breakdowns are bearish.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        "At the day's low",
        'Below the breakdown candle',
        'Back above the broken level',
      ],
      correctIndex: 2,
      explanation: 'Reclaiming the level means the breakdown failed.',
    ),
  ],
  'fake-breakout': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A fake breakout...',
      options: <String>[
        'Always runs to target',
        'Never touches the level',
        'Breaks a level and quickly falls back inside',
      ],
      correctIndex: 2,
      explanation: 'The break fails and price returns to the range.',
    ),
    LessonQuizQuestion(
      prompt: 'Why wait for the close?',
      options: <String>[
        'The app requires it',
        'Closes are cheaper',
        'Wicks often fake out above levels',
      ],
      correctIndex: 2,
      explanation: 'A close shows where buyers and sellers agreed.',
    ),
    LessonQuizQuestion(
      prompt: 'The reversal back inside the range is...',
      options: <String>[
        'A buy signal',
        'Itself a tradable setup the other way',
        'Always noise',
      ],
      correctIndex: 1,
      explanation: 'Trapped buyers often fuel the drop.',
    ),
  ],
  'reversal': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A reversal needs...',
      options: <String>[
        'A clear prior trend to reverse from',
        'A flat market',
        'Earnings that day',
      ],
      correctIndex: 0,
      explanation: 'You cannot reverse a trend that does not exist.',
    ),
    LessonQuizQuestion(
      prompt: 'After a downtrend, an early reversal sign is...',
      options: <String>[
        'A gap down',
        'A lower low',
        'A higher low',
      ],
      correctIndex: 2,
      explanation: 'Higher lows show sellers losing control.',
    ),
    LessonQuizQuestion(
      prompt: 'Where does the stop go?',
      options: <String>[
        'At the entry price',
        'At the moving average',
        'Beyond the extreme of the prior trend',
      ],
      correctIndex: 2,
      explanation: 'A new extreme means the reversal failed.',
    ),
  ],
  'pullback-entry': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Pullback entries only make sense...',
      options: <String>[
        'In any market',
        'Against the trend',
        'Inside a confirmed trend',
      ],
      correctIndex: 2,
      explanation: 'You are buying a dip in an existing uptrend.',
    ),
    LessonQuizQuestion(
      prompt: 'What signals the entry?',
      options: <String>[
        'A sign the trend is resuming, like a hammer or engulfing candle',
        'Any red candle',
        'A news headline',
      ],
      correctIndex: 0,
      explanation: 'Wait for the trend to show it is back.',
    ),
    LessonQuizQuestion(
      prompt: 'Our Swing dip rule is a version of this because it...',
      options: <String>[
        'Buys breakouts only',
        'Calls DOWN on every dip',
        'Calls UP on a sharp dip in a stock above its 200-day',
      ],
      correctIndex: 2,
      explanation: 'Dip in an uptrend = pullback entry.',
    ),
  ],
  'range-break': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A longer range usually leads to...',
      options: <String>[
        'A bigger move when it breaks',
        'No move',
        'A smaller move',
      ],
      correctIndex: 0,
      explanation: 'Ranges store energy.',
    ),
    LessonQuizQuestion(
      prompt: 'A common first target is...',
      options: <String>[
        'Double the stock price',
        'The range width added to the break',
        "Yesterday's close",
      ],
      correctIndex: 1,
      explanation: 'Measured move = range width.',
    ),
    LessonQuizQuestion(
      prompt: 'A failed range break often...',
      options: <String>[
        'Runs the same distance the other way',
        'Hits the target anyway',
        'Goes nowhere',
      ],
      correctIndex: 0,
      explanation: 'Trapped traders fuel the opposite move.',
    ),
  ],
  'trend-continuation': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A trend is intact while price makes...',
      options: <String>[
        'Lower highs and lower lows',
        'Higher highs and higher lows',
        'Equal highs',
      ],
      correctIndex: 1,
      explanation: 'That is the definition of an uptrend.',
    ),
    LessonQuizQuestion(
      prompt: 'Where do you trail stops?',
      options: <String>[
        'You never trail stops',
        'Above the latest high',
        'Under each new higher low',
      ],
      correctIndex: 2,
      explanation: "Higher lows mark the trend's structure.",
    ),
    LessonQuizQuestion(
      prompt: 'When do you exit a trend trade?',
      options: <String>[
        'On any red day',
        'When structure breaks',
        'After exactly 5 days',
      ],
      correctIndex: 1,
      explanation: 'Noise is not a reason; broken structure is.',
    ),
  ],
  'rsi-macd': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'RSI above 70 in a strong uptrend means...',
      options: <String>[
        'Not automatically a sell - it can stay high for weeks',
        'The stock will crash',
        'Sell right away',
      ],
      correctIndex: 0,
      explanation: 'Overbought can stay overbought in strong trends.',
    ),
    LessonQuizQuestion(
      prompt: 'MACD crossing above its signal line suggests...',
      options: <String>[
        'Momentum is fading',
        'Momentum is building',
        'Volume is low',
      ],
      correctIndex: 1,
      explanation: 'Above the signal line = strengthening.',
    ),
    LessonQuizQuestion(
      prompt: 'Price makes a new high but RSI does not. That is...',
      options: <String>[
        'Divergence - the move may be tiring',
        'A guaranteed reversal',
        'Confirmation',
      ],
      correctIndex: 0,
      explanation: 'Divergence is a warning, not a certainty.',
    ),
  ],
  'relative-strength': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'SPY falls 1% and the stock is flat. The stock is...',
      options: <String>[
        'Weak relative to SPY',
        'Strong relative to SPY',
        'Moving with SPY',
      ],
      correctIndex: 1,
      explanation: 'Holding up while the index drops shows strength.',
    ),
    LessonQuizQuestion(
      prompt: 'UP calls tend to work best in stocks that are...',
      options: <String>[
        'Unrelated to SPY',
        'Stronger than SPY',
        'Weaker than SPY',
      ],
      correctIndex: 1,
      explanation: 'Leaders keep leading.',
    ),
    LessonQuizQuestion(
      prompt: 'How often should you recheck relative strength?',
      options: <String>[
        'Never',
        'Once a year',
        'Regularly, like weekly',
      ],
      correctIndex: 2,
      explanation: 'Leadership rotates.',
    ),
  ],
  'gaps': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A gap fill means price...',
      options: <String>[
        "Returns to yesterday's close",
        'Halts trading',
        'Keeps running',
      ],
      correctIndex: 0,
      explanation: 'The gap is "filled" when price gets back to the prior close.',
    ),
    LessonQuizQuestion(
      prompt: 'A gap up that loses the open and VWAP makes which more likely?',
      options: <String>[
        'Gap and go',
        'A gap fill',
        'Nothing',
      ],
      correctIndex: 1,
      explanation: 'Losing both shows buyers are not defending.',
    ),
    LessonQuizQuestion(
      prompt: 'Why do our Day calls wait for the 10:00 ET bar?',
      options: <String>[
        'The market opens at 10:00',
        'Volume is lowest then',
        'The first 30 minutes sort out the gaps',
      ],
      correctIndex: 2,
      explanation: 'The open is the wildest part of the day.',
    ),
  ],
  'multi-timeframe': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Which timeframe sets the direction?',
      options: <String>[
        'Whichever is greener',
        'The 1-minute chart',
        'The higher one, like the daily chart',
      ],
      correctIndex: 2,
      explanation: 'Higher timeframe = trend; lower = timing.',
    ),
    LessonQuizQuestion(
      prompt: 'A Day DOWN call inside a daily uptrend is most likely...',
      options: <String>[
        'A mistake',
        'A pullback that may be short',
        'A new bear market',
      ],
      correctIndex: 1,
      explanation: 'It is a short-term move against the bigger trend.',
    ),
    LessonQuizQuestion(
      prompt: 'When timeframes disagree, you should...',
      options: <String>[
        'Size smaller or wait',
        'Size bigger',
        'Pick the one you like',
      ],
      correctIndex: 0,
      explanation: 'Disagreement means less edge.',
    ),
  ],
  'atr-stops': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'ATR measures...',
      options: <String>[
        "A stock's average daily range",
        'Its dividend',
        'Its average volume',
      ],
      correctIndex: 0,
      explanation: 'Average True Range = normal daily movement.',
    ),
    LessonQuizQuestion(
      prompt: 'When ATR is high, you should usually...',
      options: <String>[
        'Size smaller',
        'Size bigger',
        'Use a tighter stop than normal',
      ],
      correctIndex: 0,
      explanation: 'Smaller size keeps the dollar risk the same.',
    ),
    LessonQuizQuestion(
      prompt: 'How much does a Swing call need to move to count as a hit?',
      options: <String>[
        'Half an ATR the called way',
        '10% of the price',
        'Any amount',
      ],
      correctIndex: 0,
      explanation: 'The threshold filters out noise.',
    ),
  ],
  'discipline': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'When should you decide your trade plan?',
      options: <String>[
        'Before entering',
        'After entering',
        'After the trade closes',
      ],
      correctIndex: 0,
      explanation: 'A plan made mid-trade is a feeling.',
    ),
    LessonQuizQuestion(
      prompt: 'Edge shows up over about how many trades?',
      options: <String>[
        '30 or more',
        '1',
        '3',
      ],
      correctIndex: 0,
      explanation: 'One trade is just data.',
    ),
    LessonQuizQuestion(
      prompt: 'The biggest losses usually come from...',
      options: <String>[
        'Following your rules',
        'Market holidays',
        'Breaking your own rules',
      ],
      correctIndex: 2,
      explanation: 'Rule-breaking turns small losses into big ones.',
    ),
  ],
  'position-sizing': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A common risk per trade is...',
      options: <String>[
        '25% of the account',
        '1-2% of the account',
        'Everything on A+ setups',
      ],
      correctIndex: 1,
      explanation: 'Small fixed risk keeps you in the game.',
    ),
    LessonQuizQuestion(
      prompt: 'Position size equals...',
      options: <String>[
        'Account / number of trades',
        'Entry x stop',
        'Risk amount / (entry - stop)',
      ],
      correctIndex: 2,
      explanation: 'Work backward from what you can lose.',
    ),
    LessonQuizQuestion(
      prompt: 'In choppy markets you should size...',
      options: <String>[
        'The same as always',
        'Smaller',
        'Larger',
      ],
      correctIndex: 1,
      explanation: 'Chop raises the odds of getting stopped.',
    ),
  ],
  'stop-loss': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Where do stops belong?',
      options: <String>[
        'Nowhere',
        'At a round number',
        'Just beyond structure',
      ],
      correctIndex: 2,
      explanation: 'Structure is where the idea is proven wrong.',
    ),
    LessonQuizQuestion(
      prompt: 'Should you ever move a stop further away?',
      options: <String>[
        'Only on options',
        'Yes, if you believe in the trade',
        'No',
      ],
      correctIndex: 2,
      explanation: 'Widening stops is how small losses grow.',
    ),
    LessonQuizQuestion(
      prompt: 'A stop that is too tight...',
      options: <String>[
        'Is always safest',
        'Guarantees profit',
        'Gives the trade no room to work',
      ],
      correctIndex: 2,
      explanation: 'Normal noise will hit it.',
    ),
  ],
  'fomo': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'You missed the entry. What now?',
      options: <String>[
        'Double your size',
        'Chase it',
        'The trade is over for you - wait for the next one',
      ],
      correctIndex: 2,
      explanation: 'Chasing buys a move that is already paid for.',
    ),
    LessonQuizQuestion(
      prompt: 'Which mistake is smaller?',
      options: <String>[
        'Doing nothing',
        'They are equal',
        'Chasing',
      ],
      correctIndex: 0,
      explanation: 'Missing a trade costs nothing.',
    ),
    LessonQuizQuestion(
      prompt: 'Chasing means...',
      options: <String>[
        'Buying after the move already happened',
        'Using a limit order',
        'Waiting for a pullback',
      ],
      correctIndex: 0,
      explanation: 'You take the risk with less reward left.',
    ),
  ],
  'overtrading': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Is boredom a setup?',
      options: <String>[
        'No',
        'Only on Fridays',
        'Yes',
      ],
      correctIndex: 0,
      explanation: 'Trades need a reason, not an itch.',
    ),
    LessonQuizQuestion(
      prompt: 'More trades usually means...',
      options: <String>[
        'More costs and more variance',
        'Lower risk',
        'Guaranteed more profit',
      ],
      correctIndex: 0,
      explanation: 'Every trade pays a spread.',
    ),
    LessonQuizQuestion(
      prompt: 'If you cannot explain the setup...',
      options: <String>[
        'Take it bigger',
        'Do not take the trade',
        'Take it smaller',
      ],
      correctIndex: 1,
      explanation: 'No setup, no trade.',
    ),
  ],
  'earnings-risk': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What usually happens to IV after earnings?',
      options: <String>[
        'It stays the same',
        'It rises',
        'It drops sharply',
      ],
      correctIndex: 2,
      explanation: 'That is the IV crush.',
    ),
    LessonQuizQuestion(
      prompt: 'Can a stock fall on a great earnings beat?',
      options: <String>[
        'Yes, if guidance disappoints',
        'Only on Mondays',
        'No, never',
      ],
      correctIndex: 0,
      explanation: 'The future matters more than the past quarter.',
    ),
    LessonQuizQuestion(
      prompt: 'A common practice with options around earnings is...',
      options: <String>[
        'Double up before',
        'Hold through every report',
        'Close before, re-enter after',
      ],
      correctIndex: 2,
      explanation: 'This avoids the coin flip and the IV crush.',
    ),
  ],
  'drawdown-recovery': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'After a 50% loss, what gain gets you back to even?',
      options: <String>[
        '50%',
        '25%',
        '100%',
      ],
      correctIndex: 2,
      explanation: 'Half the money has to double.',
    ),
    LessonQuizQuestion(
      prompt: 'After a 10% loss, what gain gets you back?',
      options: <String>[
        '10%',
        '20%',
        'About 11%',
      ],
      correctIndex: 2,
      explanation: 'Losses need slightly bigger gains to recover.',
    ),
    LessonQuizQuestion(
      prompt: 'The lesson is that...',
      options: <String>[
        'Avoiding big losses matters more than picking winners',
        'Size does not matter',
        'Big losses are easy to recover',
      ],
      correctIndex: 0,
      explanation: 'Recovery gets harder fast.',
    ),
  ],
  'trade-journal': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What should you log for every trade?',
      options: <String>[
        'Only the profit',
        'Only the winners',
        'Entry, exit, size and reason',
      ],
      correctIndex: 2,
      explanation: 'You cannot fix what you do not record.',
    ),
    LessonQuizQuestion(
      prompt: 'How often should you review?',
      options: <String>[
        'Weekly',
        'Never',
        'Once a year',
      ],
      correctIndex: 0,
      explanation: 'Weekly reviews catch bad habits early.',
    ),
    LessonQuizQuestion(
      prompt: 'After reviewing, you should...',
      options: <String>[
        'Cut losing setups and lean into winners',
        'Delete the losses',
        'Trade more of everything',
      ],
      correctIndex: 0,
      explanation: 'The journal shows you where your edge is.',
    ),
  ],
  'scaling-out': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What does scaling out mean?',
      options: <String>[
        'Adding to a loser',
        'Selling part of a position as it works',
        'Selling everything at once',
      ],
      correctIndex: 1,
      explanation: 'You take some profit and keep a piece running.',
    ),
    LessonQuizQuestion(
      prompt: 'After the first partial sale, many traders move the stop to...',
      options: <String>[
        'Further away',
        'Nowhere',
        'Break-even',
      ],
      correctIndex: 2,
      explanation: 'The rest becomes a free trade.',
    ),
    LessonQuizQuestion(
      prompt: 'When should you decide your scale-out plan?',
      options: <String>[
        'Before you enter',
        'After it reverses',
        'When the trade is up big',
      ],
      correctIndex: 0,
      explanation: 'Decide in advance so emotion does not decide.',
    ),
  ],
  'three-trade-plans': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A trade driven by earnings or an FOMC meeting is a...',
      options: <String>[
        'Continuation trade',
        'Mean reversion trade',
        'Catalyst trade',
      ],
      correctIndex: 2,
      explanation: 'Catalyst trades are tied to a known event.',
    ),
    LessonQuizQuestion(
      prompt: 'A mean reversion trade usually targets...',
      options: <String>[
        'Zero',
        'The moving average',
        'A new high',
      ],
      correctIndex: 1,
      explanation: 'Overextended price snaps back toward the average.',
    ),
    LessonQuizQuestion(
      prompt: 'Why name the plan?',
      options: <String>[
        'So you do not mix strategies that should not mix',
        'It is required by brokers',
        'For taxes',
      ],
      correctIndex: 0,
      explanation: 'Each plan has different stops and targets.',
    ),
  ],
  'tilt': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Which is a sign of tilt?',
      options: <String>[
        'Taking a break',
        'Reviewing a loss before the next trade',
        'Size creeping up to win back a loss',
      ],
      correctIndex: 2,
      explanation: 'Revenge sizing is the classic tilt symptom.',
    ),
    LessonQuizQuestion(
      prompt: 'Refreshing the chart every 30 seconds is...',
      options: <String>[
        'A tilt warning sign',
        'Good discipline',
        'Required for Day calls',
      ],
      correctIndex: 0,
      explanation: 'Anxiety is driving, not the plan.',
    ),
    LessonQuizQuestion(
      prompt: 'The best response to tilt is...',
      options: <String>[
        'Trade more setups',
        'Stop trading and step away',
        'Trade bigger',
      ],
      correctIndex: 1,
      explanation: 'Walking away is the cheapest fix.',
    ),
  ],
  'small-accounts': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'On a small account, the most important thing is...',
      options: <String>[
        'Trading as often as possible',
        'Finding one big winner',
        'Small, repeatable risk per trade',
      ],
      correctIndex: 2,
      explanation: 'Survival first.',
    ),
    LessonQuizQuestion(
      prompt: 'What happened to the \$25,000 pattern day trader rule?',
      options: <String>[
        'It still applies everywhere',
        'It doubled to \$50,000',
        'FINRA replaced it in June 2026; brokers phased the change in',
      ],
      correctIndex: 2,
      explanation: 'Check how your own broker handles day trades now.',
    ),
    LessonQuizQuestion(
      prompt: 'Which calls often fit a small account better?',
      options: <String>[
        'Neither',
        'Day calls',
        'Swing calls',
      ],
      correctIndex: 2,
      explanation: 'Fewer trades, less cost, calmer entries.',
    ),
  ],
  'paper-trading': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'How many paper trades is a good first goal?',
      options: <String>[
        '500',
        '20-30',
        '1',
      ],
      correctIndex: 1,
      explanation: 'Enough to see your real habits.',
    ),
    LessonQuizQuestion(
      prompt: 'Paper fills compared with real fills are usually...',
      options: <String>[
        'Worse',
        'Kinder',
        'Identical',
      ],
      correctIndex: 1,
      explanation: 'Assume real trades fill a bit worse.',
    ),
    LessonQuizQuestion(
      prompt: 'When you go live, start...',
      options: <String>[
        'Smaller than your paper size',
        'Bigger to make up for lost time',
        'With your whole account',
      ],
      correctIndex: 0,
      explanation: 'Real money adds real emotion.',
    ),
  ],
  'using-the-scanner': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'How often does the trend read on a card refresh in market hours?',
      options: <String>[
        'Every 30 minutes',
        'Once a week',
        'Every second',
      ],
      correctIndex: 0,
      explanation: 'That is how cards catch reversals.',
    ),
    LessonQuizQuestion(
      prompt: 'When are Day calls made?',
      options: <String>[
        'On the 10:00 ET bar',
        'At the 9:30 open',
        'After the close',
      ],
      correctIndex: 0,
      explanation: 'The first 30 minutes show their hand first.',
    ),
    LessonQuizQuestion(
      prompt: 'A ticker has no call today. What does that mean?',
      options: <String>[
        'The stock was removed',
        'The app is broken',
        'Normal - its rules did not line up',
      ],
      correctIndex: 2,
      explanation: 'The scanner only calls when its rules agree.',
    ),
  ],
  'direction-calls': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'An UP Swing call is a hit when...',
      options: <String>[
        'It hits any price target',
        'It ticks up once',
        'The stock closes higher by more than the threshold after 10 trading days',
      ],
      correctIndex: 2,
      explanation: 'Graded on the close at the end of the window.',
    ),
    LessonQuizQuestion(
      prompt: 'What does FLAT mean?',
      options: <String>[
        'The stock barely moved either way',
        'A win',
        'A loss',
      ],
      correctIndex: 0,
      explanation: 'Flat is recorded so the hit rate stays honest.',
    ),
    LessonQuizQuestion(
      prompt: 'Why is there a threshold for a hit?',
      options: <String>[
        'To keep tiny noise moves from counting',
        'To make the record look better',
        'Brokers require it',
      ],
      correctIndex: 0,
      explanation: 'A 2-cent move is not really UP.',
    ),
  ],
  'day-vs-swing': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A Day call ends...',
      options: <String>[
        'At expiration',
        "At today's close",
        'After 10 trading days',
      ],
      correctIndex: 1,
      explanation: 'Day = today only.',
    ),
    LessonQuizQuestion(
      prompt: 'A Swing call lasts...',
      options: <String>[
        '10 trading days',
        'One hour',
        'Six months',
      ],
      correctIndex: 0,
      explanation: 'Swing calls use the daily chart.',
    ),
    LessonQuizQuestion(
      prompt: 'A stock is DOWN on the Day tab and UP on the Swing tab. Is that a contradiction?',
      options: <String>[
        'No - they answer different questions',
        'Yes, ignore both',
        'Yes, one is broken',
      ],
      correctIndex: 0,
      explanation: "Today's pullback can sit inside a bigger uptrend.",
    ),
  ],
  'order-types': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A market order fills at...',
      options: <String>[
        'Whatever price is available',
        'The midpoint, always',
        'Your chosen price',
      ],
      correctIndex: 0,
      explanation: 'Fast, but you can pay the worst price.',
    ),
    LessonQuizQuestion(
      prompt: 'For options you should usually use...',
      options: <String>[
        'A limit order',
        'A stop order to enter',
        'A market order',
      ],
      correctIndex: 0,
      explanation: 'Spreads make market orders expensive.',
    ),
    LessonQuizQuestion(
      prompt: 'A good starting limit price is...',
      options: <String>[
        'The midpoint of bid and ask',
        'The ask plus 10%',
        'The bid minus 10%',
      ],
      correctIndex: 0,
      explanation: 'Start in the middle and walk it slowly.',
    ),
  ],
  'pre-market-checklist': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What should you check first before the open?',
      options: <String>[
        'SPY, QQQ and VIX direction',
        'Your profile photo',
        'Your chat badges',
      ],
      correctIndex: 0,
      explanation: 'The market sets the tone.',
    ),
    LessonQuizQuestion(
      prompt: 'What is a daily loss limit for?',
      options: <String>[
        'A broker fee',
        'A target to reach',
        'When you hit it, the day is over',
      ],
      correctIndex: 2,
      explanation: 'It stops a bad day from becoming a bad month.',
    ),
    LessonQuizQuestion(
      prompt: 'Why look at headlines pre-market?',
      options: <String>[
        'For entertainment',
        'Earnings, Fed or news can move everything',
        'It is not useful',
      ],
      correctIndex: 1,
      explanation: 'Know the events before you trade.',
    ),
  ],
  'power-hour': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Power hour is...',
      options: <String>[
        'Lunch time',
        'The last hour, 3:00-4:00 ET',
        'The first hour',
      ],
      correctIndex: 1,
      explanation: 'Volume rises into the close.',
    ),
    LessonQuizQuestion(
      prompt: 'Breakouts that hold past 3:30 ET often...',
      options: <String>[
        'Get halted',
        'Always reverse',
        'Run into the close',
      ],
      correctIndex: 2,
      explanation: 'Late strength tends to carry.',
    ),
    LessonQuizQuestion(
      prompt: 'Failed breakouts late in the day tend to...',
      options: <String>[
        'Flush hard',
        'Drift sideways',
        'Gap up tomorrow',
      ],
      correctIndex: 0,
      explanation: 'Trapped buyers sell into the close.',
    ),
  ],
  'using-snooze': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'What does Snooze do?',
      options: <String>[
        'Logs you out',
        'Deletes your settings',
        'Pauses every push for a set window',
      ],
      correctIndex: 2,
      explanation: 'One tap, all quiet.',
    ),
    LessonQuizQuestion(
      prompt: 'When snooze ends, your notification settings are...',
      options: <String>[
        'Exactly as you left them',
        'Reset to default',
        'All turned off',
      ],
      correctIndex: 0,
      explanation: 'Snooze does not touch your preferences.',
    ),
    LessonQuizQuestion(
      prompt: 'Where do you turn on Snooze?',
      options: <String>[
        'Settings > Notifications',
        'Chat',
        'The Scanner tab',
      ],
      correctIndex: 0,
      explanation: 'The Snooze card has 1 hour, 8 hours and Until 8am.',
    ),
  ],
  'using-the-chat': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'Typing @ in chat lets you...',
      options: <String>[
        'Search the web',
        'Start a voice call',
        'Tag a person so their phone buzzes',
      ],
      correctIndex: 2,
      explanation: 'Mentions notify the person you tag.',
    ),
    LessonQuizQuestion(
      prompt: 'A muted room still...',
      options: <String>[
        'Gets messages, it just stops buzzing',
        'Gets deleted',
        'Blocks everyone',
      ],
      correctIndex: 0,
      explanation: 'Mute only silences notifications.',
    ),
    LessonQuizQuestion(
      prompt: 'How do you find an old message?',
      options: <String>[
        'Scroll forever',
        'Ask an admin',
        'Tap the magnifier in the room',
      ],
      correctIndex: 2,
      explanation: 'Search filters recent messages by text or sender.',
    ),
  ],
  'reading-track-record': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'A rule hits 50% and its baseline is 49%. Its edge is...',
      options: <String>[
        'About 1 point - barely any',
        'Huge',
        '50 points',
      ],
      correctIndex: 0,
      explanation: 'Always compare to the baseline, not to zero.',
    ),
    LessonQuizQuestion(
      prompt: 'Why does the app say "Collecting" under 30 graded calls?',
      options: <String>[
        'The rule is broken',
        'Small samples are unreliable',
        'It is waiting for payment',
      ],
      correctIndex: 1,
      explanation: 'Ten calls can look great by luck.',
    ),
    LessonQuizQuestion(
      prompt: 'Average move against you is bigger than the average move for you. That means...',
      options: <String>[
        'The rule is perfect',
        'Nothing',
        'A good hit rate can still lose money',
      ],
      correctIndex: 2,
      explanation: 'Size of wins and losses matters too.',
    ),
  ],
  'direction-to-trade': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'For a 10-day Swing call, an option should expire...',
      options: <String>[
        'Tomorrow',
        'Exactly on day 10',
        'Well past the 10-day window',
      ],
      correctIndex: 2,
      explanation: 'Give the trade more time than the window.',
    ),
    LessonQuizQuestion(
      prompt: 'Which tracks the stock more closely?',
      options: <String>[
        'A cheap far out-of-the-money option',
        'A higher-delta option near or in the money',
        'They track the same',
      ],
      correctIndex: 1,
      explanation: 'Higher delta moves more like the stock.',
    ),
    LessonQuizQuestion(
      prompt: 'When should you set your stop?',
      options: <String>[
        'Never',
        'Before you enter',
        'After it goes against you',
      ],
      correctIndex: 1,
      explanation: 'Write the exit down first.',
    ),
  ],
  'when-card-flips': <LessonQuizQuestion>[
    LessonQuizQuestion(
      prompt: 'The card flips from bull to bear while a call is open. The call is...',
      options: <String>[
        'Still graded at the end of its window',
        'Cancelled',
        'Marked a miss',
      ],
      correctIndex: 0,
      explanation: 'The call was fixed when it was made.',
    ),
    LessonQuizQuestion(
      prompt: 'What decides whether you exit?',
      options: <String>[
        'The card art',
        'Your stop',
        'The chat room',
      ],
      correctIndex: 1,
      explanation: 'The stop is the line that decides.',
    ),
    LessonQuizQuestion(
      prompt: 'A ticker keeps flipping back and forth. It is probably...',
      options: <String>[
        'Trending hard',
        'Chopping',
        'About to split',
      ],
      correctIndex: 1,
      explanation: 'Chop is where direction trades bleed.',
    ),
  ],
};
