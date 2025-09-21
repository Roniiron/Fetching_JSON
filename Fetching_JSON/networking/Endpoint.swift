//
//  Endpoint.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import Foundation

enum Endpoint {
    case posts
    
    private var path: String {
        switch self {
        case .posts:
            return "/posts"
        }
    }
    
    private var baseURL: URL {
        URL(string: "https://jsonplaceholder.typicode.com")!
    }
    
    var urlRequest: URLRequest {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}