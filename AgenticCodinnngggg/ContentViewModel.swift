//
//  ContentViewModel.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation
import Observation

@MainActor
@Observable
final class ContentViewModel {
    enum ViewState: Equatable {
        case idle
        case loading
        case loaded
        case offline
        case failed(String)
    }

    private(set) var titles: [IMDbTitle] = []
    private(set) var state: ViewState = .idle

    private let service: any IMDbServicing
    private let likedMoviesRepository: any LikedMoviesRepository
    private var lastRequestedCastID = "nm0000190"

    init(
        service: any IMDbServicing,
        likedMoviesRepository: any LikedMoviesRepository
    ) {
        self.service = service
        self.likedMoviesRepository = likedMoviesRepository
        observeLikedMoviesChanges()
    }

    convenience init() {
        self.init(
            service: IMDbService.live(),
            likedMoviesRepository: CoreDataLikedMoviesRepository(manager: CoreDataManager.shared)
        )
    }

    func loadTitles(for castID: String) async {
        guard state != .loading else {
            return
        }

        lastRequestedCastID = castID
        state = .loading

        do {
            let fetchedTitles = try await service.titles(for: castID)
            let likedIDs = try await likedMoviesRepository.fetchLikedIDs()
            titles = fetchedTitles.map { title in
                var title = title
                title.isLiked = likedIDs.contains(title.id)
                return title
            }
            state = .loaded
        } catch {
            if let networkError = error as? NetworkError, networkError.isOffline {
                state = .offline
            } else {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func refresh() async {
        await loadTitles(for: lastRequestedCastID)
    }

    func toggleLike(for titleID: String) async {
        guard let index = titles.firstIndex(where: { $0.id == titleID }) else {
            return
        }

        let movie = titles[index]
        titles[index].isLiked.toggle()

        do {
            if movie.isLiked {
                try await likedMoviesRepository.delete(movieID: titleID)
            } else {
                try await likedMoviesRepository.save(movie: titles[index])
            }
        } catch {
            titles[index].isLiked.toggle()
        }
    }

    private func observeLikedMoviesChanges() {
        NotificationCenter.default.addObserver(
            forName: .likedMoviesDidChange,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshLikedState()
            }
        }
    }

    private func refreshLikedState() async {
        guard titles.isEmpty == false else {
            return
        }

        do {
            let likedIDs = try await likedMoviesRepository.fetchLikedIDs()
            titles = titles.map { title in
                var title = title
                title.isLiked = likedIDs.contains(title.id)
                return title
            }
        } catch {
            return
        }
    }
}
