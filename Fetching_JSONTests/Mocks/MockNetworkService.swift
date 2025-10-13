//
//  MockNetworkService.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import Foundation
@testable import Fetching_JSON

final class MockNetworkService: NetworkServiceProtocol {
    var result: Result<[PostModel], NetworkError> = .success([])
    private(set) var fetchCallCount = 0
    var onFetch: (() -> Void)?
    
    func fetch<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        fetchCallCount += 1
        onFetch?()
        
        switch result {
        case .success(let posts):
            guard let result = posts as? T else {
                throw NetworkError.unexpected(NSError(domain: "", code: -1))
            }
            return result
        case .failure(let error):
            throw error
        }
    }
}
