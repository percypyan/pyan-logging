//
//  LoggerFactory.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 01/03/2026.
//

import Foundation

/// Creates pre-configured `Logger` instances scoped to a specific ``LogCategory``.
///
/// `LoggerFactory` is the main entry point for obtaining loggers. It wraps
/// swift-log's `Logger` and attaches the requested category as
/// `logger.category` metadata. Each handler decides how to use the key:
/// ``OSLogHandler`` (shipped with this package) routes `os.Logger` calls on
/// it, but any handler is free to inspect the key for its own routing,
/// display, or tagging logic -- or to ignore it entirely.
public struct LoggerFactory<Category: LogCategory>: Sendable {
	private let label: String
	private let handlerFactory: (@Sendable (String) -> any LogHandler)?
	private let handlerFactoryWithMetadata: (@Sendable (String, Logger.MetadataProvider?) -> any LogHandler)?
	private let metadataProvider: Logger.MetadataProvider?

	/// Creates a factory that produces loggers with the given subsystem label.
	///
	/// - Parameter label: The subsystem identifier passed to swift-log
	///   (typically a reverse-DNS string such as `"com.example.myapp"`).
	public init(label: String) {
		self.label = label
		self.handlerFactory = nil
		self.handlerFactoryWithMetadata = nil
		self.metadataProvider = nil
	}

	/// Creates a factory that produces loggers using a custom handler factory.
	///
	/// Use this initializer when you want full control over the `LogHandler`
	/// that backs each logger.
	///
	/// - Parameters:
	///   - label: The subsystem identifier passed to swift-log
	///     (typically a reverse-DNS string such as `"com.example.myapp"`).
	///   - factory: A closure that creates a `LogHandler` for the given label.
	public init(label: String, factory: @Sendable @escaping (String) -> any LogHandler) {
		self.label = label
		self.handlerFactory = factory
		self.handlerFactoryWithMetadata = nil
		self.metadataProvider = nil
	}

	/// Creates a factory that produces loggers using a custom handler factory
	/// that also receives swift-log's bootstrapped metadata provider.
	///
	/// swift-log passes `LoggingSystem.metadataProvider` as the closure's second
	/// argument: the provider given to `LoggingSystem.bootstrap(_:metadataProvider:)`,
	/// or `nil` if the app bootstrapped none. Forward it to your handler to keep
	/// that provider's metadata.
	///
	/// - Parameters:
	///   - label: The subsystem identifier passed to swift-log
	///     (typically a reverse-DNS string such as `"com.example.myapp"`).
	///   - factory: A closure that creates a `LogHandler` for the given label
	///     and `LoggingSystem.metadataProvider`.
	public init(label: String, factory: @Sendable @escaping (String, Logger.MetadataProvider?) -> any LogHandler) {
		self.label = label
		self.handlerFactory = nil
		self.handlerFactoryWithMetadata = factory
		self.metadataProvider = nil
	}

	/// Creates a factory that produces loggers with a metadata provider.
	///
	/// The metadata provider is set on the handler that `LoggingSystem` creates
	/// for each logger, in place of `LoggingSystem.metadataProvider`, so its
	/// dynamic metadata is included in every log message.
	/// This pairs well with ``MetadataContainer/provider``.
	///
	/// - Parameters:
	///   - label: The subsystem identifier passed to swift-log
	///     (typically a reverse-DNS string such as `"com.example.myapp"`).
	///   - metadataProvider: The metadata provider to attach to each logger.
	public init(label: String, metadataProvider: Logger.MetadataProvider) {
		self.label = label
		self.handlerFactory = nil
		self.handlerFactoryWithMetadata = nil
		self.metadataProvider = metadataProvider
	}

	/// Returns a new `Logger` configured for the given category.
	///
	/// - Parameter category: The category to associate with the logger.
	/// - Returns: A `Logger` carrying the category as
	///   ``LoggerMetadataKey/category`` metadata.
	public func logger(for category: Category) -> Logger {
		return makeLogger().categorized(category)
	}

	private func makeLogger() -> Logger {
		if let factory = handlerFactory {
			return Logger(label: label, factory: factory)
		} else if let factory = handlerFactoryWithMetadata {
			return Logger(label: label, factory: factory)
		} else if let metadataProvider {
			return Logger(label: label, metadataProvider: metadataProvider)
		}

		return Logger(label: label)
	}
}
