//
//  LikedMoviesViewModel.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation
import Observation

@MainActor
@Observable
final class LikedMoviesViewModel {
    enum ViewState: Equatable {
        case loading
        case loaded
        case empty
        case failed(String)
    }

    private(set) var movies: [LikedMovie] = []
    private(set) var state: ViewState = .loading

    private let repository: any LikedMoviesRepository

    init(repository: any LikedMoviesRepository) {
        self.repository = repository
        observeChanges()
    }

    func load() async {
        do {
            let movies = try await repository.fetchAll()
            self.movies = movies
            state = movies.isEmpty ? .empty : .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func delete(movieID: String) async {
        do {
            try await repository.delete(movieID: movieID)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    private func observeChanges() {
        NotificationCenter.default.addObserver(
            forName: .likedMoviesDidChange,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.load()
            }
        }
    }
}
