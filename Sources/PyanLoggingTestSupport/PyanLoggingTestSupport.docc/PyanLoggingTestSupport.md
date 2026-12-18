# ``PyanLoggingTestSupport``

Test doubles for code that logs through PyanLogging.

## Overview

``MockLogHandler`` records every log event in memory, so tests can assert on
what was logged: the event as the call site emitted it, and the metadata merged
from the handler, its provider and the log call.

Add the `PyanLoggingTestSupport` product to your test targets only, so it
never reaches your app:

```swift
.testTarget(
    name: "MyAppTests",
    dependencies: [
        .product(name: "PyanLoggingTestSupport", package: "pyan-logging")
    ]
)
```

Share one ``MockLogHandler/Storage`` between the handlers you create, then
read its records:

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

## Topics

### Log Handlers

- ``MockLogHandler``
- ``MockLogHandler/Storage``
- ``MockLogHandler/Record``
