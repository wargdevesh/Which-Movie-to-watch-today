//
//  NetworkError.swift
//  AgenticCodinnngggg
//
//  Created by Codex.
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatusCode(Int, Data)
    case missingAPIKey(String)
    case transport(Error)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "The server response was invalid."
        case .httpStatusCode(let statusCode, _):
            return "The server returned an unsuccessful status code: \(statusCode)."
        case .missingAPIKey(let keyName):
            return "Missing API key configuration for \(keyName)."
        case .transport(let error):
            return error.localizedDescription
        case .decoding:
            return "The server response could not be decoded."
        }
    }

    var isOffline: Bool {
        switch self {
        case .transport(let error):
            guard let urlError = error as? URLError else {
                return false
            }

            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff:
                return true
            default:
                return false
            }
        default:
            return false
        }
    }
}
