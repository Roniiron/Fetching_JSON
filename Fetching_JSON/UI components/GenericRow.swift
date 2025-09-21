//
//  GenericRow.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import SwiftUI

struct GenericRow: View {
    private let post: PostModel
    @State private var isExpanded = false
    
    init(post: PostModel) {
        self.post = post
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(post.title)
                .font(.headline)
                .lineLimit(isExpanded ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
                .animation(nil, value: isExpanded)
            
            Text(post.body)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(isExpanded ? nil : 3)
                .fixedSize(horizontal: false, vertical: true)
                .animation(nil, value: isExpanded)
            
            if !isExpanded {
                HStack {
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) {
                isExpanded.toggle()
            }
        }
    }
}