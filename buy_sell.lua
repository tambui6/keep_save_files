// © tambui6
//@version=6
// Consolidated declaration statement
indicator("Intraday Buy/Sell Signal", overlay=true)

// --- Input Parameters ---
// Trading Hours
useTradingHours = input.bool(true, "Restrict to Market Hours (9:30-16:00)", group="Trading Hours")

// Signal Options
showVXXSignals = input.bool(true, "Show VXX Signals", group="Signal Options")
showVIXSignals = input.bool(true, "Show VIX Signals", group="Signal Options")
showHYGSignals = input.bool(true, "Show HYG Signals", group="Signal Options")
showQQQSignals = input.bool(true, "Show QQQ Signals", group="Signal Options") // NEW INPUT

// --- Time Utilities ---

// Check if current time is within regular trading hours (9:30 AM - 4:00 PM ET)
inRegularHours() =>
    currentHour   = hour(time(timeframe.period))
    currentMinute = minute(time(timeframe.period))
    timeInMinutes = currentHour * 60 + currentMinute
    timeInMinutes >= 570 and timeInMinutes <= 960    // 9:30 = 570 min, 16:00 = 960 min

// Determine if we should show signals based on hours setting
shouldShowSignal() =>
    if useTradingHours
        inRegularHours()
    else
        true

// --- SPY Candle Conditions (Current Chart) ---
greencandle_spy = close[1] > open[1]
redcandle_spy = close[1] < open[1]

// --- External Candle Conditions ---
// VXX/VIX use a stronger candle definition (Green Body AND Higher Close)
greencandles_vxx = (close[1] > open[1]) and (close[1] > close[2])
redcandles_vxx = (close[1] < open[1]) and (close[1] < close[2])

greencandles_vix = (close[1] > open[1]) and (close[1] > close[2])
redcandles_vix = (close[1] < open[1]) and (close[1] < close[2])

// HYG/QQQ use a simple candle definition (Green/Red Body)
greencandle_hyg = close[1] > open[1]
redcandle_hyg = close[1] < open[1]

greencandle_qqq = close[1] > open[1] // QQQ candle conditions
redcandle_qqq = close[1] < open[1]

// --- Security Data Requests ---

// SPY data (current chart)
spy_green = request.security('AMEX:SPY', timeframe.period, greencandle_spy, lookahead=barmerge.lookahead_off)
spy_red = request.security('AMEX:SPY', timeframe.period, redcandle_spy, lookahead=barmerge.lookahead_off)

// Volatility/Risk-Off data
vxx_green = request.security('AMEX:VXX', timeframe.period, greencandles_vxx, lookahead=barmerge.lookahead_off)
vxx_red = request.security('AMEX:VXX', timeframe.period, redcandles_vxx, lookahead=barmerge.lookahead_off)

vix_green = request.security('TVC:VIX', timeframe.period, greencandles_vix, lookahead=barmerge.lookahead_off)
vix_red = request.security('TVC:VIX', timeframe.period, redcandles_vix, lookahead=barmerge.lookahead_off)

// Risk-On data
hyg_green = request.security('AMEX:HYG', timeframe.period, greencandle_hyg, lookahead=barmerge.lookahead_off)
hyg_red = request.security('AMEX:HYG', timeframe.period, redcandle_hyg, lookahead=barmerge.lookahead_off)

qqq_green = request.security('NASDAQ:QQQ', timeframe.period, greencandle_qqq, lookahead=barmerge.lookahead_off) // QQQ data
qqq_red = request.security('NASDAQ:QQQ', timeframe.period, redcandle_qqq, lookahead=barmerge.lookahead_off)

// --- Trading Conditions (Divergence Signals) ---

// VXX Conditions
sellcondition_vxx = (spy_green and vxx_green) and shouldShowSignal() and showVXXSignals
buycondition_vxx = (spy_red and vxx_red) and shouldShowSignal() and showVXXSignals

// VIX Conditions
sellcondition_vix = (spy_green and vix_green) and shouldShowSignal() and showVIXSignals
buycondition_vix = (spy_red and vix_red) and shouldShowSignal() and showVIXSignals

// HYG Conditions (SPY Green / HYG Red for SELL; SPY Red / HYG Green for BUY)
sellcondition_hyg = (spy_green and hyg_red) and shouldShowSignal() and showHYGSignals
buycondition_hyg = (spy_red and hyg_green) and shouldShowSignal() and showHYGSignals

// QQQ Conditions (Divergence)
// SELL: SPY (Green) and QQQ (Red) - SPY is outperforming QQQ/Tech
sellcondition_qqq = (spy_green and qqq_red) and shouldShowSignal() and showQQQSignals
// BUY: SPY (Red) and QQQ (Green) - QQQ/Tech is outperforming SPY
buycondition_qqq = (spy_red and qqq_green) and shouldShowSignal() and showQQQSignals

// --- Plot Signals (Updated to plotchar) ---

// VXX Plots (Volatility/Fear Divergence)
// Character: '↑' (Up Arrow) and '↓' (Down Arrow)
plotchar(buycondition_vxx, char='↑', color=color.green, size=size.small, location=location.belowbar, title="VXX Buy (Up Arrow)")
plotchar(sellcondition_vxx, char='↓', color=color.red, size=size.small, location=location.abovebar, title="VXX Sell (Down Arrow)")

// VIX Plots (Volatility/Fear Divergence - Alternate)
// Character: '⏶' (Up Triangle) and '⏷' (Down Triangle)
plotchar(buycondition_vix, char='⏶', color=color.blue, size=size.small, location=location.belowbar, title="VIX Buy (Triangle Up)")
plotchar(sellcondition_vix, char='⏷', color=color.purple, size=size.small, location=location.abovebar, title="VIX Sell (Triangle Down)")

// HYG Plots (Risk-On Divergence)
// Character: '✚' (Heavy Plus) and '✕' (Heavy Multiplication X)
plotchar(buycondition_hyg, char='★', color=color.lime, size=size.tiny, location=location.belowbar, title="HYG Buy (Plus)")
plotchar(sellcondition_hyg, char='★', color=color.maroon, size=size.tiny, location=location.abovebar, title="HYG Sell (X)")

// QQQ Plots (Tech Divergence)
// Character: '★' (Star) and '⚡' (Lightning)
plotchar(buycondition_qqq, char='✚', color=color.new(color.fuchsia, 0), size=size.tiny, location=location.belowbar, title="QQQ Buy (Star)")
plotchar(sellcondition_qqq, char='✕', color=color.new(color.orange, 0), size=size.tiny, location=location.abovebar, title="QQQ Sell (Lightning)")

// --- Alert Conditions ---
buyAlert = buycondition_vxx or buycondition_vix or buycondition_hyg or buycondition_qqq
sellAlert = sellcondition_vxx or sellcondition_vix or sellcondition_hyg or sellcondition_qqq

alertcondition(buyAlert and shouldShowSignal(), "Buy Signal", "Potential buy opportunity detected")
alertcondition(sellAlert and shouldShowSignal(), "Sell Signal", "Potential sell opportunity detected")
