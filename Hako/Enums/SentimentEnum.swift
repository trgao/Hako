//
//  SentimentEnum.swift
//  Hako
//
//  Created by Gao Tianrun on 9/7/26.
//

import Foundation

enum SentimentEnum: String, Codable {
    case all, recommended, not_recommended, mixed_feelings
    func toString() -> String {
        switch self {
        case .all: "All"
        case .recommended: "Recommended"
        case .not_recommended: "Not recommended"
        case .mixed_feelings: "Mixed feelings"
        }
    }

    func toIcon() -> String {
        switch self {
        case .all: "text.bubble"
        case .recommended: "star.fill"
        case .not_recommended: "star"
        case .mixed_feelings: "star.leadinghalf.filled"
        }
    }
}
