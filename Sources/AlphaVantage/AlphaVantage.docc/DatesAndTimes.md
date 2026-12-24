# Dates and Times

Work with market days, timestamps and time zones.

## Overview

Alpha Vantage writes most dates and times as text in a market's local time, and says which time zone separately.
AlphaVantage keeps them that way, so nothing is shifted into the wrong zone, and converts to `Date` when you ask.

### Market days

A day without a time, such as a dividend date or an earnings date, is a ``MarketDay``. It compares and sorts as a
calendar day and has no time zone.

### Timestamps

Time series bars, technical indicator values and exchange rates use ``MarketTimestamp``: a day, or a day and time,
exactly as Alpha Vantage wrote it. Each series has a `timeZone`; pass it to ``MarketTimestamp/date(in:)`` to get a
`Date`:

```swift
let intraday = try await api.timeSeriesIntraday(symbol: "IBM", interval: .fiveMinutes)
let latest = intraday.bars.first?.timestamp.date(in: intraday.timeZone)
```

A series whose time zone isn't one Foundation recognises fails to decode, instead of quietly using another zone.

### Instants

Values that name their own time zone, such as ``TopGainersLosers/lastUpdated``, and values Alpha Vantage sends in a
fixed zone, such as realtime bulk quotes and news publication times, are `Date` values.
