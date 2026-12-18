# PyanLogging

Category-based structured logging built on swift-log and Apple's unified logging system.

## Features

- Category-scoped loggers via `LoggerFactory`
- Native `os.Logger` integration via `OSLogHandler`
- Thread-safe metadata management via `MetadataContainer`
- Structured metadata attachment via `LoggerAttachable`
- Nested metadata flattening with configurable path representations

## Requirements

### Platform

- iOS 18.0+
- macOS 15.0+
- macCatalyst 18.0+
- tvOS 18.0+
- watchOS 11.0+
- visionOS 2.0+
- Linux
- Windows

> Notice: `OSLogHandler` will be unavailable on Linux and Windows.

### Toolchain

- Swift 6.2+

## Installation

Add PyanLogging to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/percypyan/pyan-logging.git", .upToNextMinor(from: "0.4.3"))
]
```

## Quick Start

```swift
import PyanLogging

// Bootstrap swift-log with OSLogHandler
LoggingSystem.bootstrap { label in
    OSLogHandler(label: label, category: "Default")
}

// Define your categories
enum AppLogCategory: String, LogCategory {
    case network
    case database
}

// Create a factory and obtain loggers
let factory = LoggerFactory<AppLogCategory>(label: "com.example.myapp")
let logger = factory.logger(for: .network)

logger.info("Request sent")
```

### Custom Handler Factory

Pass a factory closure for full control over the log handler:

```swift
let factory = LoggerFactory<AppLogCategory>(
    label: "com.example.myapp",
    factory: { label in
        OSLogHandler(label: label, category: "Default")
    }
)
```

### Categorizing an Existing Logger

Assign a category to any `Logger` instance directly:

```swift
let logger = Logger(label: "com.example.myapp")
let categorized = logger.categorized(AppLogCategory.network)
```

### Metadata Provider

Attach dynamic metadata to every logger the factory produces:

```swift
enum AppMetadataKey: String, MetadataKey {
    case userID = "user.id"
}

let metadata = MetadataContainer<AppMetadataKey>()
let factory = LoggerFactory<AppLogCategory>(
    label: "com.example.myapp",
    metadataProvider: metadata.provider
)
```

## Testing

`MockLogHandler` records log events in memory for assertions. It ships in the
separate `PyanLoggingTestSupport` product: add it to your test targets only, so
it never reaches your app.

```swift
.testTarget(
    name: "MyAppTests",
    dependencies: [
        .product(name: "PyanLoggingTestSupport", package: "pyan-logging")
    ]
)
```

```swift
import PyanLogging
import PyanLoggingTestSupport

let storage = MockLogHandler.Storage()
let logger = Logger(label: "test") { label in
    MockLogHandler(label: label, storage: storage)
}
logger.info("hello")
// storage.records.count == 1
```

## Documentation

For detailed usage and examples, see the [Getting Started](Sources/PyanLogging/PyanLogging.docc/GettingStarted.md) guide.

## License

This repository uses the MIT license.

See [LICENSE](LICENSE.md) file for details.
