//
//  TestsFixtures.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 03/03/2026.
//

import Testing
@testable import PyanLogging

// MARK: - Value Semantics Helper

// This test needs to pass for all LogHandler implementations.
// See swift-log package documentation for details:
// https://swiftpackageindex.com/apple/swift-log/1.10.1/documentation/logging/implementingaloghandler#Implement-with-value-type-semantics
func checkValueSemanticImplementation(of handler: any LogHandler) {
	var logger1 = Logger(label: "first logger")
	logger1.handler = handler
	logger1.logLevel = .debug
	logger1[metadataKey: "only-on"] = "first"

	var logger2 = logger1
	logger2.logLevel = .error                  // Must not affect logger1
	logger2[metadataKey: "only-on"] = "second" // Must not affect logger1

	// These expectations must pass
	#expect(logger1.logLevel == .debug)
	#expect(logger2.logLevel == .error)
	#expect(logger1[metadataKey: "only-on"] == "first")
	#expect(logger2[metadataKey: "only-on"] == "second")
}

// MARK: - Test LogCategory

enum TestLogCategory: String, LogCategory {
	case network
	case database
	case ui
}

struct CustomLabelCategory: LogCategory {
	let label: String
}

// MARK: - Test MetadataKey

enum FlatMetadataKey: String, MetadataKey {
	case userId = "userId"
	case sessionId = "sessionId"
}

enum PrefixedMetadataKey: String, MetadataKey {
	case userId = "userId"

	var prefix: String? { "app" }
}

enum NestedMetadataKey: String, MetadataKey {
	case userProfileName = "user.profile.name"
	case userProfileAge = "user.profile.age"
	case userEmail = "user.email"

	var nestedMetadataSeparator: String? { "." }
}

enum PrefixedNestedMetadataKey: String, MetadataKey {
	case userName = "user/name"
	case sessionID = "session/id"

	var prefix: String? { "app" }
	var nestedMetadataSeparator: String? { "/" }
}

enum MultiLevelPrefixedMetadataKey: String, MetadataKey {
	case name = "name"

	var prefix: String? { "session/user" }
	var nestedMetadataSeparator: String? { "/" }
}

enum EmptySeparatorMetadataKey: String, MetadataKey {
	case user

	var nestedMetadataSeparator: String? { "" }
}

// MARK: - Test LoggerAttachable

struct TestAttachable: LoggerAttachable {
	let logMetadata: Logger.Metadata
}
