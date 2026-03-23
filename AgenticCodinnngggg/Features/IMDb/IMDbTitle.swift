//
//  IMDbTitle.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

struct IMDbTitle: Decodable, Identifiable, Sendable {
    let id: String
    let url: URL?
    let primaryTitle: String
    let originalTitle: String
    let type: String
    let description: String?
    let primaryImage: URL?
    let contentRating: String?
    let isAdult: Bool
    let releaseDate: String?
    let startYear: Int?
    let endYear: Int?
    let runtimeMinutes: Int?
    let genres: [String]?
    let averageRating: Double?
    let numVotes: Int?
    var isLiked: Bool = false

    enum CodingKeys: String, CodingKey {
        case id
        case url
        case primaryTitle
        case originalTitle
        case type
        case description
        case primaryImage
        case contentRating
        case isAdult
        case releaseDate
        case startYear
        case endYear
        case runtimeMinutes
        case genres
        case averageRating
        case numVotes
    }

    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        url = try container.decodeIfPresent(URL.self, forKey: .url)
        primaryTitle = try container.decode(String.self, forKey: .primaryTitle)
        originalTitle = try container.decode(String.self, forKey: .originalTitle)
        type = try container.decode(String.self, forKey: .type)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        primaryImage = try container.decodeIfPresent(URL.self, forKey: .primaryImage)
        contentRating = try container.decodeIfPresent(String.self, forKey: .contentRating)
        isAdult = try container.decode(Bool.self, forKey: .isAdult)
        releaseDate = try container.decodeIfPresent(String.self, forKey: .releaseDate)
        startYear = try container.decodeIfPresent(Int.self, forKey: .startYear)
        endYear = try container.decodeIfPresent(Int.self, forKey: .endYear)
        runtimeMinutes = try container.decodeIfPresent(Int.self, forKey: .runtimeMinutes)
        genres = try container.decodeIfPresent([String].self, forKey: .genres)
        averageRating = try container.decodeIfPresent(Double.self, forKey: .averageRating)
        numVotes = try container.decodeIfPresent(Int.self, forKey: .numVotes)
    }
}
