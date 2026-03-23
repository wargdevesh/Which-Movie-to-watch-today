//
//  LikedMovie.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

struct LikedMovie: Identifiable, Equatable, Sendable {
    let id: String
    let primaryTitle: String
    let primaryImageURL: URL?
    let releaseDate: String?
    let startYear: Int?
    let averageRating: Double?
    let description: String?
    let savedAt: Date
}
