//
//  APIKeyProviding.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

protocol APIKeyProviding: Sendable {
    nonisolated func apiKey() throws -> String
}

struct BundleAPIKeyProvider: APIKeyProviding, Sendable {
    let bundle: Bundle
    let infoDictionaryKey: String

    nonisolated init(bundle: Bundle = .main, infoDictionaryKey: String) {
        self.bundle = bundle
        self.infoDictionaryKey = infoDictionaryKey
    }

    nonisolated func apiKey() throws -> String {
        guard
            let value = bundle.object(forInfoDictionaryKey: infoDictionaryKey) as? String,
            value.isEmpty == false
        else {
            throw NetworkError.missingAPIKey(infoDictionaryKey)
        }

        return value
    }
}
