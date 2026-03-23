//
//  Endpoint.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

protocol Endpoint<Response>: Sendable {
    associatedtype Response: Decodable

    nonisolated var scheme: String { get }
    nonisolated var host: String { get }
    nonisolated var path: String { get }
    nonisolated var method: HTTPMethod { get }
    nonisolated var queryItems: [URLQueryItem] { get }
    nonisolated var headers: [String: String] { get }
    nonisolated var body: Data? { get }
    nonisolated var decoder: JSONDecoder { get }
}

extension Endpoint {
    nonisolated var scheme: String { "https" }
    nonisolated var queryItems: [URLQueryItem] { [] }
    nonisolated var headers: [String: String] { [:] }
    nonisolated var body: Data? { nil }
    nonisolated var decoder: JSONDecoder { JSONDecoder() }
}
