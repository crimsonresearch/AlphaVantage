# Managing the API Key

Supply a fixed key, or fetch it for each request.

## Overview

``APIKeyModifier`` adds the `apikey` query item to each request. It only adds it to requests for
`www.alphavantage.co`, so the key isn't sent anywhere else, and printing or dumping the modifier shows `<redacted>`.

### Use a fixed key

```swift
let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "YOUR_KEY")])
```

### Fetch the key for each request

If the key isn't known when you create the client, or can change (a key in the Keychain, rotation, a key per user),
pass a closure. It's called for every request:

```swift
let api = AlphaVantage(requestModifiers: [APIKeyModifier { try await keychain.alphaVantageKey() }])
```

For more structure, conform a type to ``APIKeyProvider`` and pass it to
``APIKeyModifier/init(provider:allowedHosts:)``.

### Send the key through a proxy

If your requests go through a proxy, list its host in `allowedHosts`. The key is only added for the hosts listed.

### Failures

If the closure or provider throws, or returns an empty key, the request fails without being sent.
