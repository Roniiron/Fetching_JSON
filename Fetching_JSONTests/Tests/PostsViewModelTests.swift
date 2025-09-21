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
    private var mockClient: MockHTTPClient!
    
    override func setUp() {
        super.setUp()
        mockClient = MockHTTPClient()
        sut = PostsViewModel(client: mockClient)
    }
    
    override func tearDown() {
        sut = nil
        mockClient = nil
        super.tearDown()
    }
    
    func test_fetchPosts_whenSuccessful_shouldUpdateState() async {
        let posts = [
            PostModel(userId: 1, id: 1, title: "Test", body: "Test body"),
            PostModel(userId: 1, id: 2, title: "Test 2", body: "Test body 2")
        ]
        mockClient.result = .success(posts)
        
        sut.fetchPosts()
        
        let expectation = XCTestExpectation(description: "Fetch posts")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if case .loaded(let loadedPosts) = self.sut.state {
                XCTAssertEqual(loadedPosts.count, 2, "Should load exactly 2 posts")
                XCTAssertEqual(loadedPosts.first?.id, 1, "First post should have ID 1")
                print("✅ Successfully loaded posts with correct data")
            } else {
                XCTFail("Expected loaded state with posts")
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    func test_fetchPosts_whenError_shouldUpdateState() async {
        mockClient.result = .failure(NetworkError.invalidResponseType)
        
        sut.fetchPosts()
        
        let expectation = XCTestExpectation(description: "Fetch posts error")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if case .error = self.sut.state {
                print("✅ Successfully handled network error")
            } else {
                XCTFail("Expected error state")
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    func test_toggleFilter_shouldFilterPostsCorrectly() async {
        let posts = [
            PostModel(userId: 1, id: 1, title: "Test", body: "Test body"),
            PostModel(userId: 1, id: 51, title: "Test 2", body: "Test body 2")
        ]
        mockClient.result = .success(posts)
        
        sut.fetchPosts()
        
        // Wait for posts to load
        let expectation = XCTestExpectation(description: "Load posts")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.sut.toggleFilter()
            
            if case .loaded(let filteredPosts) = self.sut.state {
                XCTAssertEqual(filteredPosts.count, 1, "Should filter out posts with ID >= 50")
                XCTAssertEqual(filteredPosts.first?.id, 1, "Remaining post should have ID < 50")
                print("✅ Successfully filtered posts")
            } else {
                XCTFail("Expected loaded state with filtered posts")
            }
            expectation.fulfill()
        }
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    func test_toggleFilter_shouldToggleFilterFlag() {
        XCTAssertFalse(sut.isFiltered, "Should start unfiltered")
        
        sut.toggleFilter()
        XCTAssertTrue(sut.isFiltered, "Should be filtered after toggle")
        
        sut.toggleFilter()
        XCTAssertFalse(sut.isFiltered, "Should be unfiltered after second toggle")
        
        print("✅ Successfully toggled filter state")
    }
    
    func test_initialState_shouldBeIdle() {
        if case .idle = sut.state {
            print("✅ Successfully verified initial idle state")
        } else {
            XCTFail("Expected idle state")
        }
    }
    
    func test_multipleFetchCalls_shouldOnlyFetchOnce() async {
        let expectation = XCTestExpectation(description: "Fetch called")
        mockClient.onFetch = { expectation.fulfill() }
        
        sut.fetchPosts()
        sut.fetchPosts() // Second call should be ignored
        
        await fulfillment(of: [expectation], timeout: 1.0)
        XCTAssertEqual(mockClient.fetchCallCount, 1, "Should only fetch once despite multiple calls")
        print("✅ Successfully prevented duplicate fetches")
    }
}
