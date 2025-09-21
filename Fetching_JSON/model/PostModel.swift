//
//  Post.swift
//  Fetching_JSON
//
//  Created by Roni on 21. 9. 2025..
//

import Foundation

struct PostModel: Identifiable, Decodable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}
