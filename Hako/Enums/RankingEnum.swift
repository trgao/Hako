//
//  RankingEnum.swift
//  Hako
//
//  Created by Gao Tianrun on 8/1/26.
//

import Foundation

enum RankingEnum: String {
    case all, tv, ova, movie, special, manga, lightnovels, novels, oneshots, manhwa, manhua, bypopularity, favorite

    func toString() -> String {
        switch self {
        case .bypopularity: "Popularity"
        case .favorite: "Favourites"
        case .lightnovels: "Light novels"
        case .all: "All"
        default: self.rawValue.formatMediaType()
        }
    }

    func toIcon() -> String {
        switch self {
        case .all: "star"
        case .tv, .ova: "tv"
        case .movie: "movieclapper"
        case .special: "sparkles.tv"
        case .manga, .manhwa, .manhua: "book"
        case .lightnovels, .novels: "book.closed"
        case .oneshots: "book.pages"
        case .bypopularity: "popcorn"
        case .favorite: "heart"
        }
    }
}
