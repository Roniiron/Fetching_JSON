//
//  PostsViewModelTests.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import XCTest
@testable import Fetching_JSON

@MainActor
final class PostsViewModelTests: XCTestCase {
    private var sut: PostsViewModel!
    private var mockNetworkService: MockNetworkService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        sut = PostsViewModel(networkService: mockNetworkService)
    }
    
    override func tearDown() {
        sut = nil
        mockNetworkService = nil
        super.tearDown()
    }
    
    func test_fetchPosts_whenSuccessful_shouldUpdateState() async {
        let posts = [
            PostModel(userId: 1, id: 1, title: "Test", body: "Test body"),
            PostModel(userId: 1, id: 2, title: "Test 2", body: "Test body 2")
        ]
        mockNetworkService.result = .success(posts)
        
        await sut.fetchPosts()
        
        if case .loaded(let loadedPosts) = sut.state {
            XCTAssertEqual(loadedPosts.count, 2, "Should load exactly 2 posts")
            XCTAssertEqual(loadedPosts.first?.id, 1, "First post should have ID 1")
            print("Successfully loaded posts with correct data")
        } else {
            XCTFail("Expected loaded state with posts")
        }
    }
    
    func test_fetchPosts_whenError_shouldUpdateState() async {
        mockNetworkService.result = .failure(NetworkError.invalidResponseType)
        
        await sut.fetchPosts()
        
        if case .error = sut.state {
            print("Successfully handled network error")
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func test_toggleFilter_shouldFilterPostsCorrectly() async {
        let posts = [
            PostModel(userId: 1, id: 1, title: "Test", body: "Test body"),
            PostModel(userId: 1, id: 51, title: "Test 2", body: "Test body 2")
        ]
        mockNetworkService.result = .success(posts)
        
        // Load posts first
        await sut.fetchPosts()
        
        // Then toggle filter
        sut.toggleFilter()
        
        if case .loaded(let filteredPosts) = sut.state {
            XCTAssertEqual(filteredPosts.count, 1, "Should filter out posts with ID >= 50")
            XCTAssertEqual(filteredPosts.first?.id, 1, "Remaining post should have ID < 50")
            print("Successfully filtered posts")
        } else {
            XCTFail("Expected loaded state with filtered posts")
        }
    }
    
    func test_toggleFilter_shouldToggleFilterFlag() {
        XCTAssertFalse(sut.isFiltered, "Should start unfiltered")
        
        sut.toggleFilter()
        XCTAssertTrue(sut.isFiltered, "Should be filtered after toggle")
        
        sut.toggleFilter()
        XCTAssertFalse(sut.isFiltered, "Should be unfiltered after second toggle")
        
        print("Successfully toggled filter state")
    }
    
    func test_initialState_shouldBeIdle() {
        if case .idle = sut.state {
            print("Successfully verified initial idle state")
        } else {
            XCTFail("Expected idle state")
        }
    }
    
    func test_multipleFetchCalls_shouldOnlyFetchOnce() async {
        mockNetworkService.onFetch = { }
        
        await sut.fetchPosts()
        await sut.fetchPosts() // Second call should be ignored
        
        XCTAssertEqual(mockNetworkService.fetchCallCount, 1, "Should only fetch once despite multiple calls")
        print("Successfully prevented duplicate fetches")
    }
}
