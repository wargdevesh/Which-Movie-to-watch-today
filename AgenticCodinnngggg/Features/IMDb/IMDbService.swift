//
//  IMDbService.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

protocol IMDbServicing: Sendable {
    nonisolated func titles(for castID: String) async throws -> [IMDbTitle]
}

struct IMDbService: IMDbServicing, Sendable {
    let networkClient: any NetworkClient
    nonisolated func titles(for castID: String) async throws -> [IMDbTitle] {
        try await networkClient.send(IMDbCastTitlesEndpoint(castID: castID))
    }
}

extension IMDbService {
    nonisolated static func live(
        apiKeyProvider: APIKeyProviding = BundleAPIKeyProvider(infoDictionaryKey: "RAPIDAPI_KEY"),
        session: URLSession = .shared
    ) -> IMDbService {
        let requestBuilder = URLRequestBuilder(
            authorizer: RapidAPIRequestAuthorizer(
                apiHost: "imdb236.p.rapidapi.com",
                apiKeyProvider: apiKeyProvider
            )
        )

        return IMDbService(
            networkClient: URLSessionNetworkClient(
                session: session,
                requestBuilder: requestBuilder
            )
        )
    }
}
