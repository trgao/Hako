//
//  InterestStackEntry.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import Foundation

struct InterestStackEntry: Codable, Sendable, Identifiable, Hashable {
    var id: Int { malId }
    let malId: Int
    let images: Images?
    let authorScore: Int?
    let note: String?
    let title: String
    let type: String?
    let airedFromYear: Int?
    let episodes: Int?
    let publishedFromYear: Int?
    let volumes: Int?
}
