//
//  NetworkError.swift
//  Hako
//
//  Created by Gao Tianrun on 11/11/24.
//

enum NetworkError: Error {
    case badResponse
    case notFound
    case badStatusCode(_ statusCode: Int)
    case badData
    case invalidURL
    case invalidRefreshToken
    case outOfRetries
    case jsonParseFailure
    case cancelledLogin
    case unknownError(_ error: Error)

    var description: String {
        switch self {
        case .badResponse: "Bad http response"
        case .notFound: "Request failed 404"
        case let .badStatusCode(statusCode): "Request failed \(statusCode)"
        case .badData: "Data is not of correct type"
        case .invalidURL: "Invalid url"
        case .invalidRefreshToken: "Refresh token is no longer valid"
        case .outOfRetries: "Retried same api call too many times"
        case .jsonParseFailure: "Error parsing json"
        case .cancelledLogin: "User cancelled login"
        case let .unknownError(error): "Unknown error occurred: \(error.localizedDescription)"
        }
    }
}
