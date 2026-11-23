# AlphaVantage

## Stock Market API, Reimagined

1. Realtime & historical stock market data APIs
2. Forex, commodity & crypto data feeds
3. 60+ technical & economic indicators
4. Market news API & sentiments
5. Global coverage

To use the `API`

```
import AlphaVantage
let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "demo")])
```

Replace `demo` with your API key. `APIKeyModifier` adds it to each request and only sends it to `www.alphavantage.co`.
