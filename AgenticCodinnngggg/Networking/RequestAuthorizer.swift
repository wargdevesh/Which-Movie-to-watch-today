//
//  RequestAuthorizer.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

protocol RequestAuthorizing: Sendable {
    nonisolated func headers(for host: String) throws -> [String: String]
}

struct RapidAPIRequestAuthorizer: RequestAuthorizing, Sendable {
    let apiHost: String
    let apiKeyProvider: APIKeyProviding
    let hostHeaderField: String
    let apiKeyHeaderField: String

    nonisolated init(
        apiHost: String,
        apiKeyProvider: APIKeyProviding,
        hostHeaderField: String = "x-rapidapi-host",
        apiKeyHeaderField: String = "x-rapidapi-key"
    ) {
        self.apiHost = apiHost
        self.apiKeyProvider = apiKeyProvider
        self.hostHeaderField = hostHeaderField
        self.apiKeyHeaderField = apiKeyHeaderField
    }

    nonisolated func headers(for host: String) throws -> [String: String] {
        guard host == apiHost else {
            return [:]
        }

        return [
            hostHeaderField: apiHost,
            apiKeyHeaderField: try apiKeyProvider.apiKey()
        ]
    }
}
