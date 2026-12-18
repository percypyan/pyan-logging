//
//  MockLogHandlerTests.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 18/12/2026.
//

import Testing
import PyanLogging
import PyanLoggingTestSupport

@Suite("MockLogHandler")
struct MockLogHandlerTests {

	@Test("Records every log emitted concurrently")
	func recordsConcurrentLogs() async {
		let storage = MockLogHandler.Storage()
		let logger = Logger(label: "test") { MockLogHandler(label: $0, storage: storage) }

		await withTaskGroup(of: Void.self) { group in
			for index in 0..<1_000 {
				group.addTask { logger.info("\(index)") }
			}
		}

		#expect(storage.records.count == 1_000)
	}
}
