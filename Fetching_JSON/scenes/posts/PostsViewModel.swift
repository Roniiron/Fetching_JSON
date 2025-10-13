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
    
    private let networkService: NetworkServiceProtocol
    private var allPosts: [PostModel] = []
    
    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }
}

// MARK: - Public
extension PostsViewModel {
    @MainActor
    func fetchPosts() async {
        guard case .idle = state else { return }
        
        state = .loading
        
        do {
            let posts: [PostModel] = try await networkService.fetch(.posts)
            allPosts = posts
            state = .loaded(filterPosts())
        } catch {
            if let networkError = error as? NetworkError {
                state = .error(networkError)
            } else {
                state = .error(.unexpected(error))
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
    func retry() {
        state = .idle
        Task {
            await fetchPosts()
        }
    }
}

// MARK: - Private
private extension PostsViewModel {
    func filterPosts() -> [PostModel] {
        isFiltered ? allPosts.filter { $0.id < 50 } : allPosts
    }
}

// MARK: - View State
extension PostsViewModel {
    enum ViewState {
        case idle
        case loading
        case loaded([PostModel])
        case error(NetworkError)
        
    }
}
