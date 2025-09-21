//
//  NetworkError.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidResponseType
    case invalidStatusCode(Int)
    case parsing(Error)
    case unexpected(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidResponseType:
            return "Invalid response type - expected HTTP response"
        case .invalidStatusCode(let code):
            return "Server returned invalid status code: \(code)"
        case .parsing(let error):
            return "Failed to parse response: \(error.localizedDescription)"
        case .unexpected(let error):
            return "Unexpected error: \(error.localizedDescription)"
        }
    }
}