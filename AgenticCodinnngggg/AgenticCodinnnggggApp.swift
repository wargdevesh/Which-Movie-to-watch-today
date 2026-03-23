//
//  AgenticCodinnnggggApp.swift
//  AgenticCodinnngggg
//
//  Created by Devesh Pandey on 20/03/26.
//

import SwiftUI

@main
struct AgenticCodinnnggggApp: App {
    @StateObject private var coordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            CoordinatorRootView(coordinator: coordinator)
                .ignoresSafeArea()
        }
    }
}
