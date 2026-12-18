//
//  LoggerMetadata+Merging.swift
//  PyanLogging
//
//  Created by Perceval Archimbaud on 18/12/2026.
//

extension Logger.Metadata {
	/// Merges a handler's metadata with its provider's and a log call's,
	/// each source overriding the previous ones on a shared key.
	package static func merged(
		base: Logger.Metadata,
		provider: Logger.MetadataProvider?,
		explicit: Logger.Metadata?
	) -> Logger.Metadata {
		var metadata = base

		if let provided = provider?.get(), !provided.isEmpty {
			metadata.merge(provided, uniquingKeysWith: { _, provided in provided })
		}

		if let explicit, !explicit.isEmpty {
			metadata.merge(explicit, uniquingKeysWith: { _, explicit in explicit })
		}

		return metadata
	}
}
