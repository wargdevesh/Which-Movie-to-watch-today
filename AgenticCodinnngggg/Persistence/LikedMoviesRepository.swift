//
//  LikedMoviesRepository.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import CoreData
import Foundation

protocol LikedMoviesRepository: Sendable {
    func fetchAll() async throws -> [LikedMovie]
    func fetchLikedIDs() async throws -> Set<String>
    func save(movie: IMDbTitle) async throws
    func delete(movieID: String) async throws
}

struct CoreDataLikedMoviesRepository: LikedMoviesRepository, Sendable {
    let manager: CoreDataManager

    func fetchAll() async throws -> [LikedMovie] {
        try await manager.performRead { context in
            let request = LikedMovieRecord.fetchRequest()
            request.sortDescriptors = [
                NSSortDescriptor(key: "savedAt", ascending: false)
            ]

            return try context.fetch(request).map(\.likedMovie)
        }
    }

    func fetchLikedIDs() async throws -> Set<String> {
        try await manager.performRead { context in
            let request = NSFetchRequest<NSDictionary>(entityName: "LikedMovieRecord")
            request.resultType = .dictionaryResultType
            request.propertiesToFetch = ["id"]

            let rows = try context.fetch(request)
            let ids = rows.compactMap { $0["id"] as? String }
            return Set(ids)
        }
    }

    func save(movie: IMDbTitle) async throws {
        try await manager.performBackgroundWrite { context in
            let request = LikedMovieRecord.fetchRequest()
            request.fetchLimit = 1
            request.predicate = NSPredicate(format: "id == %@", movie.id)

            let record = try context.fetch(request).first ?? LikedMovieRecord(context: context)
            record.id = movie.id
            record.primaryTitle = movie.primaryTitle
            record.primaryImageURLString = movie.primaryImage?.absoluteString
            record.releaseDate = movie.releaseDate
            record.startYear = movie.startYear.map(NSNumber.init(value:))
            record.averageRating = movie.averageRating.map(NSNumber.init(value:))
            record.movieDescription = movie.description
            record.savedAt = Date()
        }
    }

    func delete(movieID: String) async throws {
        try await manager.performBackgroundWrite { context in
            let request = LikedMovieRecord.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", movieID)

            let records = try context.fetch(request)
            records.forEach(context.delete)
        }
    }
}
