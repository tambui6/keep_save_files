//@version=6
indicator("0DTE Master", overlay=true, max_labels_count=500)

// ==========================================
// --- INPUTS ---
// ==========================================
emaLen      = input.int(9, "Momentum EMA Length")
volLen      = input.int(20, "Volume SMA Length")
morningOnly = input.bool(false, "Only Show Morning Signals (9:30-11:30)")

// ==========================================
// --- SESSION LOGIC (NY TIME) ---
// ==========================================
// Full week 123456 (Includes Friday)
is_market_open = not na(time(timeframe.period, "0930-1600:123456", "America/New_York"))
is_morning     = not na(time(timeframe.period, "0930-1130:123456", "America/New_York"))
can_trigger    = morningOnly ? is_morning : is_market_open

// ==========================================
// --- DATA FETCHING (SPY FOCUS) ---
// ==========================================
// We pull SPY data specifically for the logic score
spyClose = request.security("AMEX:SPY", timeframe.period, close)
spyVol   = request.security("AMEX:SPY", timeframe.period, volume)

// Internals
qqqClose = request.security("NASDAQ:QQQ", timeframe.period, close)
vixClose = request.security("CBOE:VIX", timeframe.period, close)
hygClose = request.security("AMEX:HYG", timeframe.period, close)
spyVwap  = ta.vwap(spyClose)

// ==========================================
// --- LOGIC & SCORING ---
// ==========================================
spyEma          = ta.ema(spyClose, emaLen)
isBullishTrend  = spyClose > spyEma
isAboveVwap     = spyClose > spyVwap
isGrowthLeading = (qqqClose / spyClose) > ta.sma(qqqClose / spyClose, 20)
isVixDropping   = vixClose < ta.sma(vixClose, 20)
isHygStrong     = hygClose > ta.sma(hygClose, 20)
isHighVol       = spyVol > ta.sma(spyVol, volLen)

int score = (isBullishTrend ? 1 : 0) + (isAboveVwap ? 1 : 0) + (isGrowthLeading ? 1 : 0) + (isVixDropping ? 1 : 0) + (isHygStrong ? 1 : 0) + (isHighVol ? 1 : 0)

// --- SIGNAL STABILITY LOGIC ---
var int last_label_bar = 0
buyCondition  = can_trigger and ta.crossover(score, 4)
sellCondition = can_trigger and ta.crossunder(score, 2)

// ==========================================
// --- MINIMALIST LABELS ---
// ==========================================
if buyCondition and bar_index > last_label_bar
    last_label_bar := bar_index
    label.new(bar_index, low, text="CALL", color=color.green, textcolor=color.white, style=label.style_label_up, yloc=yloc.belowbar, size=size.small)

if sellCondition and bar_index > last_label_bar
    last_label_bar := bar_index
    label.new(bar_index, high, text="PUT", color=color.red, textcolor=color.white, style=label.style_label_down, yloc=yloc.abovebar, size=size.small)

// ==========================================
// --- BACKGROUND REGIMES ---
// ==========================================
bgcolor(can_trigger and score >= 5 ? color.new(color.green, 85) : can_trigger and score <= 1 ? color.new(color.red, 85) : na)