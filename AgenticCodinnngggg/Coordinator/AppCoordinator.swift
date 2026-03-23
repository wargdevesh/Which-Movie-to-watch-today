//
//  AppCoordinator.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Combine
import SwiftUI
import UIKit

@MainActor
final class AppCoordinator: NSObject, ObservableObject {
    let navigationController = UINavigationController()

    private let likedMoviesRepository: any LikedMoviesRepository

    override init() {
        likedMoviesRepository = CoreDataLikedMoviesRepository(manager: CoreDataManager.shared)
        super.init()
        navigationController.navigationBar.prefersLargeTitles = false
    }

    func start() -> UIViewController {
        showContent()
        return navigationController
    }

    @objc
    func showLikedMovies() {
        let viewModel = LikedMoviesViewModel(repository: likedMoviesRepository)
        let view = LikedMoviesView(viewModel: viewModel)
        let controller = UIHostingController(rootView: view)
        controller.title = "Liked Movies"
        navigationController.pushViewController(controller, animated: true)
    }

    func showMovieDetail(_ title: IMDbTitle) {
        let controller = UIHostingController(rootView: TitleDetailView(title: title))

        if let sheet = controller.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }

        navigationController.present(controller, animated: true)
    }

    private func showContent() {
        let viewModel = ContentViewModel(
            service: IMDbService.live(),
            likedMoviesRepository: likedMoviesRepository
        )
        let view = ContentView(
            viewModel: viewModel,
            onCardTapped: { [weak self] title in
                self?.showMovieDetail(title)
            }
        )
        let controller = UIHostingController(rootView: view)
        controller.title = "What To Watch Today!"
        controller.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "heart.fill"),
            style: .plain,
            target: self,
            action: #selector(showLikedMovies)
        )
        navigationController.setViewControllers([controller], animated: false)
    }
}
