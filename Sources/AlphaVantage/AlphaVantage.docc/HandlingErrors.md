# Handling Errors and Rate Limits

Tell invalid input, rejected calls, rate limits and bad responses apart.

## Overview

Alpha Vantage answers most errors with HTTP 200 and a message in the body. The client turns those messages into
``AlphaVantageError`` values, so a failed call throws instead of returning an empty model.

| Error | When |
| --- | --- |
| ``AlphaVantageError/invalid(_:)`` | A parameter is invalid, such as an empty symbol. Nothing was sent. |
| ``AlphaVantageError/errorMessage(_:)`` | Alpha Vantage rejected the call, for example an unknown symbol. |
| ``AlphaVantageError/information(_:)`` | A rate-limit notice, or the endpoint needs a premium key. |
| `DecodingError` | The response didn't have the expected shape or values. |
| `URLError` | A network failure, or a missing API key. |

```swift
do {
  let quote = try await api.globalQuote(symbol: "IBM")
} catch AlphaVantageError.information(let message) {
  // Rate limited, or the endpoint needs a premium key.
}
```

### Rate limits and premium endpoints

The free key allows a limited number of requests per day. When you reach it, calls throw
``AlphaVantageError/information(_:)`` until the limit resets. Endpoints that Alpha Vantage's documentation marks as
premium, such as realtime options and intraday forex, throw the same error with a free key.

### Strict decoding

A number, date or timestamp that doesn't parse fails with `DecodingError` rather than becoming `0` or a guessed
value, so a value you receive is the value Alpha Vantage sent.
