//
//  CoordinatorRootView.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import SwiftUI
import UIKit

struct CoordinatorRootView: UIViewControllerRepresentable {
    @ObservedObject var coordinator: AppCoordinator

    func makeUIViewController(context: Context) -> UIViewController {
        coordinator.start()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
    }
}
