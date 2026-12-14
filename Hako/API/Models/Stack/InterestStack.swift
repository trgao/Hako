//
//  InterestStack.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import Foundation

struct InterestStack: Codable, Sendable, Identifiable, Hashable {
    var id: Int { malId }
    let malId: Int
    let title: String
    let description: String?
    let authorUsername: String?
    let entryCount: Int
    let restackCount: Int
    let stackType: TypeEnum
    let entries: [InterestStackEntry]?

    // Used to check if the model has been loaded from API or just used information from previous page
    func isEmpty() -> Bool {
        return entries == nil
    }
}
