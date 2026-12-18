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
        case .listScore: "list_score"
        case .listUpdatedAt: "list_updated_at"
        case .animeTitle: "anime_title"
        case .animeStartDate: "anime_start_date"
        case .mangaTitle: "manga_title"
        case .mangaStartDate: "manga_start_date"
        case .score: "score"
        case .members: "members"
        case .title: "title"
        case .startDate: "start_date"
        case .createdAt: "created_at"
        case .restackCount: "restack_count"
        case .entryCount: "entry_count"
        default: ""
        }
    }

    func toDirection() -> String {
        self == .title ? "asc" : "desc"
    }

    func toString() -> String {
        switch self {
        case .listScore: "By user score"
        case .mean, .score: "By score"
        case .listUpdatedAt: "By last update"
        case .animeTitle, .mangaTitle, .title: "By title"
        case .animeStartDate, .mangaStartDate, .startDate: "By start date"
        case .noOfUsers, .members: "By members"
        case .createdAt: "By created at"
        case .restackCount: "By restacks"
        case .entryCount: "By entries"
        }
    }

    func toIcon() -> String {
        switch self {
        case .listScore, .mean, .score: "star"
        case .listUpdatedAt: "arrow.trianglehead.clockwise.rotate.90"
        case .animeTitle, .mangaTitle, .title: "character"
        case .animeStartDate, .mangaStartDate, .startDate, .createdAt: "calendar"
        case .noOfUsers, .members: "person.2"
        case .restackCount, .entryCount: "number.sign"
        }
    }
}
