//
//  LoggerMetadata+MergingTests.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 18/12/2026.
//

import Testing
@testable import PyanLogging

@Suite("Logger.Metadata.merged")
struct LoggerMetadataMergingTests {

	@Test("Merges handler metadata with explicit metadata")
	func mergesHandlerAndExplicit() {
		let result = Logger.Metadata.merged(
			base: ["handler": "base"],
			provider: nil,
			explicit: ["explicit": "extra"]
		)
		#expect(result == ["handler": "base", "explicit": "extra"])
	}

	@Test("Explicit metadata overrides handler metadata for same key")
	func explicitOverridesHandler() {
		let result = Logger.Metadata.merged(
			base: ["key": "from-handler"],
			provider: nil,
			explicit: ["key": "from-explicit"]
		)
		#expect(result["key"] == "from-explicit")
	}

	@Test("Merges provider metadata into the result")
	func mergesProviderMetadata() {
		let provider = Logger.MetadataProvider { ["provided": "dynamic"] }
		let result = Logger.Metadata.merged(
			base: [:],
			provider: provider,
			explicit: nil
		)
		#expect(result["provided"] == "dynamic")
	}
}
