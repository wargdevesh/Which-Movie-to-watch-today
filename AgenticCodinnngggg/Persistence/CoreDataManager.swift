//
//  CoreDataManager.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import CoreData
import Foundation

extension Notification.Name {
    static let likedMoviesDidChange = Notification.Name("likedMoviesDidChange")
}

final class CoreDataManager {
    static let shared = CoreDataManager()

    let persistentContainer: NSPersistentContainer

    var readContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    init(inMemory: Bool = false) {
        let container = NSPersistentContainer(
            name: "LikedMoviesStore",
            managedObjectModel: Self.managedObjectModel
        )

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Failed to load persistent stores: \(error)")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer = container
    }

    func performRead<T>(
        _ block: @escaping (NSManagedObjectContext) throws -> T
    ) async throws -> T {
        let context = readContext

        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                do {
                    continuation.resume(returning: try block(context))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func performBackgroundWrite(
        _ block: @escaping (NSManagedObjectContext) throws -> Void
    ) async throws {
        let context = persistentContainer.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        try await withCheckedThrowingContinuation { continuation in
            context.perform {
                do {
                    try block(context)

                    if context.hasChanges {
                        try context.save()
                        NotificationCenter.default.post(name: .likedMoviesDidChange, object: context)
                    }

                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

private extension CoreDataManager {
    static var managedObjectModel: NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "LikedMovieRecord"
        entity.managedObjectClassName = NSStringFromClass(LikedMovieRecord.self)

        let id = NSAttributeDescription()
        id.name = "id"
        id.attributeType = .stringAttributeType
        id.isOptional = false

        let primaryTitle = NSAttributeDescription()
        primaryTitle.name = "primaryTitle"
        primaryTitle.attributeType = .stringAttributeType
        primaryTitle.isOptional = false

        let primaryImageURLString = NSAttributeDescription()
        primaryImageURLString.name = "primaryImageURLString"
        primaryImageURLString.attributeType = .stringAttributeType
        primaryImageURLString.isOptional = true

        let releaseDate = NSAttributeDescription()
        releaseDate.name = "releaseDate"
        releaseDate.attributeType = .stringAttributeType
        releaseDate.isOptional = true

        let startYear = NSAttributeDescription()
        startYear.name = "startYear"
        startYear.attributeType = .integer64AttributeType
        startYear.isOptional = true

        let averageRating = NSAttributeDescription()
        averageRating.name = "averageRating"
        averageRating.attributeType = .doubleAttributeType
        averageRating.isOptional = true

        let movieDescription = NSAttributeDescription()
        movieDescription.name = "movieDescription"
        movieDescription.attributeType = .stringAttributeType
        movieDescription.isOptional = true

        let savedAt = NSAttributeDescription()
        savedAt.name = "savedAt"
        savedAt.attributeType = .dateAttributeType
        savedAt.isOptional = false

        entity.properties = [
            id,
            primaryTitle,
            primaryImageURLString,
            releaseDate,
            startYear,
            averageRating,
            movieDescription,
            savedAt
        ]

        let idIndex = NSFetchIndexDescription(
            name: "likedMovieIDIndex",
            elements: [
                NSFetchIndexElementDescription(property: id, collationType: .binary)
            ]
        )
        entity.indexes = [idIndex]

        model.entities = [entity]
        return model
    }
}
