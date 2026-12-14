//
//  SortEnum.swift
//  Hako
//
//  Created by Gao Tianrun on 8/1/26.
//

import Foundation

enum SortEnum: String {
    case listScore, mean, listUpdatedAt, animeTitle, animeStartDate, mangaTitle, mangaStartDate, noOfUsers, score, members, title, startDate, createdAt, restackCount, entryCount

    func toParameter() -> String {
        switch self {
        case .listScore: return "list_score"
        case .listUpdatedAt: return "list_updated_at"
        case .animeTitle: return "anime_title"
        case .animeStartDate: return "anime_start_date"
        case .mangaTitle: return "manga_title"
        case .mangaStartDate: return "manga_start_date"
        case .score: return "score"
        case .members: return "members"
        case .title: return "title"
        case .startDate: return "start_date"
        case .createdAt: return "created_at"
        case .restackCount: return "restack_count"
        case .entryCount: return "entry_count"
        default: return ""
        }
    }

    func toDirection() -> String {
        self == .title ? "asc" : "desc"
    }

    func toString() -> String {
        switch self {
        case .listScore: return "By user score"
        case .mean, .score: return "By score"
        case .listUpdatedAt: return "By last update"
        case .animeTitle, .mangaTitle, .title: return "By title"
        case .animeStartDate, .mangaStartDate, .startDate: return "By start date"
        case .noOfUsers, .members: return "By members"
        case .createdAt: return "By creation date"
        case .restackCount: return "By restack count"
        case .entryCount: return "By entry count"
        }
    }

    func toIcon() -> String {
        switch self {
        case .listScore, .mean, .score: return "star"
        case .listUpdatedAt: return "arrow.trianglehead.clockwise.rotate.90"
        case .animeTitle, .mangaTitle, .title: return "character"
        case .animeStartDate, .mangaStartDate, .startDate, .createdAt: return "calendar"
        case .noOfUsers, .members: return "person.2"
        case .restackCount, .entryCount: return "number.sign"
        }
    }
}
