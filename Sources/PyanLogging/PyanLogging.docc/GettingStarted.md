# Getting Started

Set up structured, category-based logging in your application.

## Overview

This guide walks through bootstrapping the logging system, defining
categories, creating loggers, and attaching metadata.

## Bootstrapping

PyanLogging ships with ``OSLogHandler``, which routes log messages to
Apple's unified logging system. Register it at app launch:

```swift
import PyanLogging

LoggingSystem.bootstrap { label in
    OSLogHandler(label: label, category: "Default")
}
```

## Defining Categories

Create a `String`-backed enum conforming to ``LogCategory``:

```swift
enum AppLogCategory: String, LogCategory {
    case network
    case database
    case ui
}
```

The default ``LogCategory/label`` implementation upper-cases the first
character of the raw value (e.g. `"network"` becomes `"Network"`,
`"staticGolfMap"` becomes `"StaticGolfMap"`). Override
``LogCategory/label`` for custom formatting.

## Creating Loggers

Use ``LoggerFactory`` to produce loggers scoped to a category:

```swift
let factory = LoggerFactory<AppLogCategory>(label: "com.example.myapp")
let networkLogger = factory.logger(for: .network)

networkLogger.info("Request completed")
```

The factory attaches the category as `logger.category` metadata on every
logger it produces. Each handler decides how to use the key:
``OSLogHandler`` (shipped with this package) routes `os.Logger` calls on
it, but any handler is free to inspect the key for its own routing,
display, or tagging logic -- or to ignore it entirely.

### Custom Handler Factory

If you need full control over the log handler, pass a factory closure:

```swift
let factory = LoggerFactory<AppLogCategory>(
    label: "com.example.myapp",
    factory: { label in
        OSLogHandler(label: label, category: "Default")
    }
)
```

A variant also receives the metadata provider swift-log passes in:
`LoggingSystem.metadataProvider`, which is `nil` unless the app bootstrapped
one with `LoggingSystem.bootstrap(_:metadataProvider:)`. Forward it to your
handler to keep that provider's metadata:

```swift
let factory = LoggerFactory<AppLogCategory>(
    label: "com.example.myapp",
    factory: { label, metadataProvider in
        OSLogHandler(
            label: label,
            category: "Default",
            metadataProvider: metadataProvider
        )
    }
)
```

### Metadata Style

``OSLogHandler`` supports different metadata formatting styles via
``MetadataFormatter/MetadataStyle``. Pass the desired style at initialization:

```swift
LoggingSystem.bootstrap { label in
    OSLogHandler(
        label: label,
        category: "Default",
        metadataStyle: .multiline
    )
}
```

Available styles:

| Style | Output |
|---|---|
| ``MetadataFormatter/MetadataStyle/oneLine`` (default) | `> key1 = value1 \| key2 = value2` |
| ``MetadataFormatter/MetadataStyle/multiline`` | Each pair on its own `> ` prefixed line |
| ``MetadataFormatter/MetadataStyle/dictionary`` | The metadata dictionary is printed on multiple lines, keys sorted |
| ``MetadataFormatter/MetadataStyle/hidden`` | Metadata is omitted entirely |

### Metadata Provider

To attach dynamic metadata to every logger the factory produces, pass a
``MetadataContainer/provider``:

```swift
let metadata = MetadataContainer<AppMetadataKey>()
let factory = LoggerFactory<AppLogCategory>(
    label: "com.example.myapp",
    metadataProvider: metadata.provider
)
```

### Categorizing an Existing Logger

If you already have a `Logger` instance created outside of
``LoggerFactory``, you can assign a category to it directly with
`categorized(_:)`:

```swift
let logger = Logger(label: "com.example.myapp")
let categorized = logger.categorized(AppLogCategory.network)

categorized.info("Request completed")
```

## Managing Global Metadata

``MetadataContainer`` provides a thread-safe store for metadata that
should appear on every log message. Define your keys with ``MetadataKey``:

```swift
enum AppMetadataKey: String, MetadataKey {
    case userId
    case sessionId
}

let metadata = MetadataContainer<AppMetadataKey>()
metadata
    .update(.userId, value: "abc-123")
    .update(.sessionId, value: "session-456")
```

Pass the container's ``MetadataContainer/provider`` to your log handler
so metadata is included automatically:

```swift
LoggingSystem.bootstrap { label in
    OSLogHandler(
        label: label,
        category: "Default",
        metadataProvider: metadata.provider
    )
}
```

## Attaching Contextual Metadata

Conform types to ``LoggerAttachable`` to let them contribute metadata to
a logger:

```swift
struct User: LoggerAttachable {
    let id: String
    let name: String

    var logMetadata: Logger.Metadata {
        ["id": .string(id), "name": .string(name)]
    }
}

let user = User(id: "42", name: "John Doe")
logger
    .attaching(key: "user", user)
    .info("Profile loaded")
// With OSLogHandler's default `.oneLine` style, the metadata line
// includes, sorted among any existing metadata:
// user.id = 42 | user.name = John Doe
```
