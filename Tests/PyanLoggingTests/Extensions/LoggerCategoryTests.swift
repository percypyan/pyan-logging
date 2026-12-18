//
//  LoggerCategoryTests.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 04/03/2026.
//

import Testing
@testable import PyanLogging
import PyanLoggingTestSupport

@Suite("Logger.categorized")
struct LoggerCategoryTests {

	@Test("Attaches logger.category to the logger's metadata")
	func attachesCategoryMetadata() {
		var logger = Logger(label: "test")
		logger.handler = MockLogHandler(label: "test")

		let categorized = logger.categorized(TestLogCategory.network)

		#expect(categorized[metadataKey: "logger.category"] == "Network")
	}

	@Test("Does not mutate the original logger")
	func originalNotMutated() {
		var logger = Logger(label: "test")
		logger.handler = MockLogHandler(label: "test")

		_ = logger.categorized(TestLogCategory.network)

		#expect(logger[metadataKey: "logger.category"] == nil)
	}

	@Test("Uses LogCategory.label as category value")
	func usesLabelProperty() {
		var logger = Logger(label: "test")
		logger.handler = MockLogHandler(label: "test")

		let custom = CustomLabelCategory(label: "My Custom Category")
		let categorized = logger.categorized(custom)

		#expect(categorized[metadataKey: "logger.category"] == "My Custom Category")
	}
}
