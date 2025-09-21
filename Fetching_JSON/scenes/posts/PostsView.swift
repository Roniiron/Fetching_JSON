//
//  PostsView.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import SwiftUI

struct PostsView: View {
    @StateObject private var viewModel: PostsViewModel
    @State private var isReloading = false
    
    init(viewModel: PostsViewModel = PostsViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    LoadingView()
                case .error(let error):
                    ErrorView(error: error) {
                        viewModel.fetchPosts()
                    }
                case .loaded(let posts):
                    VStack(spacing: 0) {
                        HStack {
                            Text("Showing \(posts.count) posts")
                                .foregroundColor(.secondary)
                                .font(.caption)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 4)
                        .background(Color.secondary.opacity(0.1))
                        
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(posts) { post in
                                    GenericRow(post: post)
                                        .padding(.horizontal, 8)
                                        .transition(.opacity)
                                        .opacity(isReloading ? 0.5 : 1)
                                        .animation(.easeInOut(duration: 0.3), value: isReloading)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
            }
            .navigationTitle("Posts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            withAnimation {
                                isReloading = true
                            }
                            
                            try? await Task.sleep(nanoseconds: 150_000_000)
                            
                            withAnimation {
                                viewModel.toggleFilter()
                                isReloading = false
                            }
                        }
                    }) {
                        HStack {
                            Text(viewModel.isFiltered ? "Show All" : "Filter ID < 50")
                            Image(systemName: viewModel.isFiltered ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        }
                    }
                }
            }
        }
        .task {
            viewModel.fetchPosts()
        }
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading posts...")
                .foregroundColor(.secondary)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ErrorView: View {
    let error: NetworkError
    let retry: () -> Void
    
    var body: some View {
        VStack {
            Text(error.localizedDescription)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding()
            Button("Retry", action: retry)
                .buttonStyle(.bordered)
        }
    }
}