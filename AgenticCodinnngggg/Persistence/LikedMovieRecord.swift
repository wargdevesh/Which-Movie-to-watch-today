//
//  LikedMovieRecord.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import CoreData
import Foundation

@objc(LikedMovieRecord)
final class LikedMovieRecord: NSManagedObject {
    @NSManaged var id: String
    @NSManaged var primaryTitle: String
    @NSManaged var primaryImageURLString: String?
    @NSManaged var releaseDate: String?
    @NSManaged var startYear: NSNumber?
    @NSManaged var averageRating: NSNumber?
    @NSManaged var movieDescription: String?
    @NSManaged var savedAt: Date
}

extension LikedMovieRecord {
    @nonobjc
    class func fetchRequest() -> NSFetchRequest<LikedMovieRecord> {
        NSFetchRequest<LikedMovieRecord>(entityName: "LikedMovieRecord")
    }

    var likedMovie: LikedMovie {
        LikedMovie(
            id: id,
            primaryTitle: primaryTitle,
            primaryImageURL: primaryImageURLString.flatMap(URL.init(string:)),
            releaseDate: releaseDate,
            startYear: startYear?.intValue,
            averageRating: averageRating?.doubleValue,
            description: movieDescription,
            savedAt: savedAt
        )
    }
}
