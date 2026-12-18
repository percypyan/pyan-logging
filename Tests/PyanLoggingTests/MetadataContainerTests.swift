//
//  MetadataContainerTests.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 04/03/2026.
//

import Testing
@testable import PyanLogging

@Suite("MetadataContainer")
struct MetadataContainerTests {

	@Test("Init with no arguments creates empty metadata")
	func initEmpty() {
		let container = MetadataContainer<FlatMetadataKey>()
		#expect(container.metadata == [:])
	}

	@Test("Init with initial metadata preserves values")
	func initWithMetadata() {
		let initial: Logger.Metadata = ["userId": "42", "sessionId": "abc"]
		let container = MetadataContainer<FlatMetadataKey>(initial)
		#expect(container.metadata == initial)
	}

	@Test("Flat key update stores string value")
	func flatKeyUpdate() {
		let container = MetadataContainer<FlatMetadataKey>()
		container.update(.userId, value: "user-1")
		#expect(container.metadata["userId"] == "user-1")
	}

	@Test("Flat key removal with nil")
	func flatKeyRemoval() {
		let container = MetadataContainer<FlatMetadataKey>()
		container.update(.userId, value: "user-1")
		container.update(.userId, value: nil as String?)
		#expect(container.metadata["userId"] == nil)
	}

	@Test("Chaining updates returns self and accumulates values")
	func chainingUpdates() {
		let container = MetadataContainer<FlatMetadataKey>()
		container
			.update(.userId, value: "user-1")
			.update(.sessionId, value: "session-1")

		#expect(container.metadata["userId"] == "user-1")
		#expect(container.metadata["sessionId"] == "session-1")
	}

	@Test("Nested key with separator creates nested dictionaries")
	func nestedKeySeparator() {
		let container = MetadataContainer<NestedMetadataKey>()
		container.update(.userProfileName, value: .string("John Doe"))

		// rawValue "user.profile.name" with separator "." -> ["user": ["profile": ["name": "John Doe"]]]
		let expected: Logger.Metadata = [
			"user": [
				"profile": [
					"name": "John Doe"
				]
			]
		]
		#expect(container.metadata == expected)
	}

	@Test("Nested key removal prunes the levels it leaves empty")
	func nestedKeyRemoval() {
		let container = MetadataContainer<NestedMetadataKey>()
		container.update(.userProfileName, value: .string("John Doe"))
		container.update(.userEmail, value: .string("john@example.com"))
		container.update(.userProfileName, value: nil as Logger.Metadata.Value?)

		let expected: Logger.Metadata = [
			"user": [
				"email": "john@example.com"
			]
		]
		#expect(container.metadata == expected)
	}

	@Test("Removing an absent nested key creates no level")
	func absentNestedKeyRemoval() {
		let container = MetadataContainer<NestedMetadataKey>()
		container.update(.userProfileName, value: nil as Logger.Metadata.Value?)

		#expect(container.metadata == [:])
	}

	#if os(macOS) || os(Linux) || os(Windows)
	@Test("Nesting under a non-dictionary value fails an assertion")
	func nestingUnderNonDictionaryAsserts() async {
		await #expect(processExitsWith: .failure) {
			let container = MetadataContainer<NestedMetadataKey>(["user": "John Doe"])
			container.update(.userEmail, value: .string("john@example.com"))
		}
	}

	@Test("Updating a key with an empty separator traps")
	func emptySeparatorTraps() async {
		await #expect(processExitsWith: .failure) {
			let container = MetadataContainer<EmptySeparatorMetadataKey>()
			container.update(.user, value: .string("John Doe"))
		}
	}
	#endif

	@Test("Prefix is prepended to key")
	func prefixedKey() {
		let container = MetadataContainer<PrefixedMetadataKey>()
		container.update(.userId, value: "user-1")
		#expect(container.metadata["app.userId"] == "user-1")
	}

	@Test("Prefix becomes the outermost level of a nested key")
	func prefixedNestedKey() {
		let container = MetadataContainer<PrefixedNestedMetadataKey>()
		container.update(.userName, value: .string("John Doe"))

		let expected: Logger.Metadata = [
			"app": [
				"user": [
					"name": "John Doe"
				]
			]
		]
		#expect(container.metadata == expected)
	}

	@Test("Prefix containing the separator spans several levels")
	func multiLevelPrefix() {
		let container = MetadataContainer<MultiLevelPrefixedMetadataKey>()
		container.update(.name, value: .string("John Doe"))

		let expected: Logger.Metadata = [
			"session": [
				"user": [
					"name": "John Doe"
				]
			]
		]
		#expect(container.metadata == expected)
	}

	@Test("Key of a nested key joins its prefix with the separator")
	func nestedKeyJoinsPrefixWithSeparator() {
		#expect(PrefixedNestedMetadataKey.userName.key == "app/user/name")
	}

	@Test("Prefixed nested keys accumulate under their shared prefix")
	func prefixedNestedKeysShareParent() {
		let container = MetadataContainer<PrefixedNestedMetadataKey>()
		container.update(.userName, value: .string("John Doe"))
		container.update(.sessionID, value: .string("session-7"))

		let expected: Logger.Metadata = [
			"app": [
				"user": [
					"name": "John Doe"
				],
				"session": [
					"id": "session-7"
				]
			]
		]
		#expect(container.metadata == expected)
	}

	@Test("Provider returns current metadata snapshot")
	func providerReturnsMetadata() {
		let container = MetadataContainer<FlatMetadataKey>()
		container.update(.userId, value: "user-1")

		let provided = container.provider.get()
		#expect(provided == container.metadata)
	}

	@Test("Dictionary convenience update")
	func dictionaryConvenience() {
		let container = MetadataContainer<FlatMetadataKey>()
		let dict: Logger.Metadata = ["nested": "value"]
		container.update(.userId, value: dict)
		#expect(container.metadata["userId"] == .dictionary(dict))
	}

	@Test("Array convenience update")
	func arrayConvenience() {
		let container = MetadataContainer<FlatMetadataKey>()
		let array: [Logger.MetadataValue] = ["a", "b"]
		container.update(.userId, value: array)
		#expect(container.metadata["userId"] == .array(array))
	}

	@Test("CustomStringConvertible convenience update")
	func customStringConvertibleConvenience() {
		let container = MetadataContainer<FlatMetadataKey>()
		container.update(.userId, value: 42)
		#expect(container.metadata["userId"] == .stringConvertible(42))
	}
}
