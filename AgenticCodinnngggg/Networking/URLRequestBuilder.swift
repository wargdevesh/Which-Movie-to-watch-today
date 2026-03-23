//
//  URLRequestBuilder.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

struct URLRequestBuilder: Sendable {
    let authorizer: (any RequestAuthorizing)?

    nonisolated func makeRequest<Response>(for endpoint: some Endpoint<Response>) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = endpoint.scheme
        components.host = endpoint.host
        components.path = endpoint.path
        components.queryItems = endpoint.queryItems.isEmpty ? nil : endpoint.queryItems

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body

        let authorizedHeaders = try authorizer?.headers(for: endpoint.host) ?? [:]
        let allHeaders = endpoint.headers.merging(authorizedHeaders) { _, new in new }

        for (field, value) in allHeaders {
            request.setValue(value, forHTTPHeaderField: field)
        }

        return request
    }
}
