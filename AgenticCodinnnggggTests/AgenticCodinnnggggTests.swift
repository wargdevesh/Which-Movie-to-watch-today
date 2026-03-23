//
//  AgenticCodinnnggggTests.swift
//  AgenticCodinnnggggTests
//
//  Created by Devesh Pandey on 20/03/26.
//

import Foundation
import Testing
@testable import AgenticCodinnngggg

struct AgenticCodinnnggggTests {
    @Test func requestBuilderIncludesRapidAPIHeaders() throws {
        let requestBuilder = URLRequestBuilder(
            authorizer: RapidAPIRequestAuthorizer(
                apiHost: "imdb236.p.rapidapi.com",
                apiKeyProvider: StaticAPIKeyProvider(value: "test-key")
            )
        )

        let request = try requestBuilder.makeRequest(for: IMDbCastTitlesEndpoint(castID: "nm0000190"))

        #expect(request.url?.absoluteString == "https://imdb236.p.rapidapi.com/api/imdb/cast/nm0000190/titles")
        #expect(request.httpMethod == "GET")
        #expect(request.value(forHTTPHeaderField: "x-rapidapi-host") == "imdb236.p.rapidapi.com")
        #expect(request.value(forHTTPHeaderField: "x-rapidapi-key") == "test-key")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
    }

    @Test func imdbTitleDecodesFromAPIResponse() throws {
        let data = Data(
            """
            [
              {
                "id": "tt27706593",
                "url": "https://www.imdb.com/title/tt27706593/",
                "primaryTitle": "The Rivals of Amziah King",
                "originalTitle": "The Rivals of Amziah King",
                "type": "movie",
                "description": "A sample description.",
                "primaryImage": "https://m.media-amazon.com/images/example.jpg",
                "contentRating": null,
                "isAdult": false,
                "releaseDate": "2025-08-21",
                "startYear": 2025,
                "endYear": null,
                "runtimeMinutes": 130,
                "genres": ["Crime", "Drama", "Thriller"],
                "averageRating": 8,
                "numVotes": 284
              }
            ]
            """.utf8
        )

        let titles = try JSONDecoder().decode([IMDbTitle].self, from: data)

        #expect(titles.count == 1)
        #expect(titles.first?.id == "tt27706593")
        #expect(titles.first?.primaryTitle == "The Rivals of Amziah King")
        #expect(titles.first?.startYear == 2025)
        #expect(titles.first?.averageRating == 8)
    }
}

private struct StaticAPIKeyProvider: APIKeyProviding, Sendable {
    let value: String

    nonisolated func apiKey() throws -> String {
        value
    }
}
