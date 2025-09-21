//
//  PostsViewModel.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import Foundation

final class PostsViewModel: ObservableObject {
    @Published private(set) var state = ViewState.idle
    @Published private(set) var isFiltered = false
    
    private let client: HTTPClient
    private var allPosts: [PostModel] = []
    
    init(client: HTTPClient = URLSessionHTTPClient()) {
        self.client = client
    }
    
    @MainActor
    func fetchPosts() {
        guard case .idle = state else { return }
        
        state = .loading
        
        Task {
            do {
                allPosts = try await client.fetch(.posts)
                state = .loaded(filterPosts())
            } catch {
                if let networkError = error as? NetworkError {
                    state = .error(networkError)
                } else {
                    state = .error(.unexpected(error))
                }
            }
        }
    }
    
    @MainActor
    func toggleFilter() {
        isFiltered.toggle()
        if case .loaded = state {
            state = .loaded(filterPosts())
        }
    }
    
    @MainActor
    private func filterPosts() -> [PostModel] {
        isFiltered ? allPosts.filter { $0.id < 50 } : allPosts
    }
}

extension PostsViewModel {
    enum ViewState {
        case idle
        case loading
        case loaded([PostModel])
        case error(NetworkError)
    }
}