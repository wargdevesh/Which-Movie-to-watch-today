//
//  NetworkClient.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

protocol NetworkClient: Sendable {
    nonisolated func send<Response>(_ endpoint: some Endpoint<Response>) async throws -> Response
}
