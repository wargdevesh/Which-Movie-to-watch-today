//
//  URLSessionNetworkClient.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

struct URLSessionNetworkClient: NetworkClient, Sendable {
    let session: URLSession
    let requestBuilder: URLRequestBuilder

    nonisolated init(
        session: URLSession = .shared,
        requestBuilder: URLRequestBuilder
    ) {
        self.session = session
        self.requestBuilder = requestBuilder
    }

    nonisolated func send<Response>(_ endpoint: some Endpoint<Response>) async throws -> Response {
        let request = try requestBuilder.makeRequest(for: endpoint)

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            guard (200 ..< 300).contains(httpResponse.statusCode) else {
                throw NetworkError.httpStatusCode(httpResponse.statusCode, data)
            }

            do {
                return try endpoint.decoder.decode(Response.self, from: data)
            } catch {
                throw NetworkError.decoding(error)
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.transport(error)
        }
    }
}
