//
//  IMDbCastTitlesEndpoint.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

struct IMDbCastTitlesEndpoint: Endpoint, Sendable {
    typealias Response = [IMDbTitle]

    let castID: String

    nonisolated var host: String { "imdb236.p.rapidapi.com" }
    nonisolated var path: String { "/api/imdb/cast/\(castID)/titles" }
    nonisolated var method: HTTPMethod { .get }

    nonisolated var headers: [String: String] {
        [
            "Content-Type": "application/json"
        ]
    }
}
