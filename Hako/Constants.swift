//
//  Constants.swift
//  Hako
//
//  Created by Gao Tianrun on 30/11/25.
//

import SwiftUI

struct Constants {
    static let user = "@me"

    // Tabs
    static let topTab = 0
    static let scheduleTab = 0
    static let seasonsTab = 1
    static let exploreTab = 2
    static let myListTab = 3
    static let settingsTab = 4

    static let colorSchemes: [ColorScheme?] = [nil, .light, .dark]
    static let accentColors: [Color] = [.blue, .teal, .orange, .pink, .indigo, .purple, .green, .brown]
    static let listImageSize: ImageSizeEnum = UIDevice.current.userInterfaceIdiom == .phone ? .small : .medium

    static let ranks = ["🥇", "🥈", "🥉"]
    static let currentYear = Calendar(identifier: .gregorian).dateComponents([.year], from: .now).year ?? 2001
    static let currentSeason = seasons[((Calendar(identifier: .gregorian).dateComponents([.month], from: .now).month ?? 9) - 1) / 3] // map the current month to the current season
    static let seasons: [SeasonEnum] = [.winter, .spring, .summer, .fall]
    static let searchTypes: [SearchEnum] = [.anime, .manga, .character, .person]
    static let sentiments: [SentimentEnum] = [.all, .recommended, .mixed_feelings, .not_recommended]

    static let exploreItems = ["anime", "manga", "characters", "people", "stacks", "news", "top"]
    static let exploreItemIcons = [
        "anime": "tv.fill",
        "manga": "book.fill",
        "characters": "person.crop.circle.fill",
        "people": "person.fill",
        "stacks": "square.stack.3d.up.fill",
        "news": "newspaper.fill",
        "top": "medal.fill"
    ]

    // Since genres should not change much, I have decided to hard code this instead of relying on third party API genres endpoint
    static let animeGenres = [
        1: "Action",
        2: "Adventure",
        5: "Avant Garde",
        46: "Award Winning",
        28: "Boys Love",
        4: "Comedy",
        8: "Drama",
        10: "Fantasy",
        26: "Girls Love",
        47: "Gourmet",
        14: "Horror",
        7: "Mystery",
        22: "Romance",
        24: "Sci-Fi",
        36: "Slice Of Life",
        30: "Sports",
        37: "Supernatural",
        41: "Suspense",
        9: "Ecchi",
        49: "Erotica"
    ]
    static let animeGenreKeys = [1, 2, 5, 46, 28, 4, 8, 10, 26, 47, 14, 7, 22, 24, 36, 30, 37, 41, 9, 49]
    static let animeThemes = [
        50: "Adult Cast",
        51: "Anthropomorphic",
        52: "CGDCT",
        53: "Childcare",
        54: "Combat Sports",
        81: "Crossdressing",
        55: "Delinquents",
        39: "Detective",
        56: "Educational",
        57: "Gag Humour",
        58: "Gore",
        35: "Harem",
        59: "High Stakes Game",
        13: "Historical",
        60: "Idols (Female)",
        61: "Idols (Male)",
        62: "Isekai",
        63: "Iyashikei",
        64: "Love Polygon",
        74: "Love Status Quo",
        65: "Magical Sex Shift",
        66: "Mahou Shoujo",
        17: "Martial Arts",
        18: "Mecha",
        67: "Medical",
        38: "Military",
        19: "Music",
        6: "Mythology",
        68: "Organised Crime",
        69: "Otaku Culture",
        20: "Parody",
        70: "Performing Arts",
        71: "Pets",
        40: "Psychological",
        3: "Racing",
        72: "Reincarnation",
        73: "Reverse Harem",
        21: "Samurai",
        23: "School",
        75: "Showbiz",
        29: "Space",
        11: "Strategy Game",
        31: "Super Power",
        76: "Survival",
        77: "Team Sports",
        78: "Time Travel",
        82: "Urban Fantasy",
        32: "Vampire",
        79: "Video Game",
        83: "Villainess",
        80: "Visual Arts",
        48: "Workplace"
    ]
    static let animeThemeKeys = [50, 51, 52, 53, 54, 81, 55, 39, 56, 57, 58, 35, 59, 13, 60, 61, 62, 63, 64, 74, 65, 66, 17, 18, 67, 38, 19, 6, 68, 69, 20, 70, 71, 40, 3, 72, 73, 21, 23, 75, 29, 11, 31, 76, 77, 78, 82, 32, 79, 83, 80, 48]
    static let animeDemographics = [
        43: "Josei",
        15: "Kids",
        42: "Seinen",
        25: "Shoujo",
        27: "Shounen"
    ]
    static let animeDemographicKeys = [43, 15, 42, 25, 27]

    static let mangaGenres = [
        1: "Action",
        2: "Adventure",
        5: "Avant Garde",
        46: "Award Winning",
        28: "Boys Love",
        4: "Comedy",
        8: "Drama",
        10: "Fantasy",
        26: "Girls Love",
        47: "Gourmet",
        14: "Horror",
        7: "Mystery",
        22: "Romance",
        24: "Sci-Fi",
        36: "Slice Of Life",
        30: "Sports",
        37: "Supernatural",
        45: "Suspense",
        9: "Ecchi",
        49: "Erotica"
    ]
    static let mangaGenreKeys = [1, 2, 5, 46, 28, 4, 8, 10, 26, 47, 14, 7, 22, 24, 36, 30, 37, 45, 9, 49]
    static let mangaThemes = [
        50: "Adult Cast",
        51: "Anthropomorphic",
        52: "CGDCT",
        53: "Childcare",
        54: "Combat Sports",
        44: "Crossdressing",
        55: "Delinquents",
        39: "Detective",
        56: "Educational",
        57: "Gag Humour",
        58: "Gore",
        35: "Harem",
        59: "High Stakes Game",
        13: "Historical",
        60: "Idols (Female)",
        61: "Idols (Male)",
        62: "Isekai",
        63: "Iyashikei",
        64: "Love Polygon",
        75: "Love Status Quo",
        65: "Magical Sex Shift",
        66: "Mahou Shoujo",
        17: "Martial Arts",
        18: "Mecha",
        67: "Medical",
        68: "Memoir",
        38: "Military",
        19: "Music",
        6: "Mythology",
        69: "Organised Crime",
        70: "Otaku Culture",
        20: "Parody",
        71: "Performing Arts",
        72: "Pets",
        40: "Psychological",
        3: "Racing",
        73: "Reincarnation",
        74: "Reverse Harem",
        21: "Samurai",
        23: "School",
        76: "Showbiz",
        29: "Space",
        11: "Strategy Game",
        31: "Super Power",
        77: "Survival",
        78: "Team Sports",
        79: "Time Travel",
        83: "Urban Fantasy",
        32: "Vampire",
        80: "Video Game",
        81: "Villainess",
        82: "Visual Arts",
        48: "Workplace"
    ]
    static let mangaThemeKeys = [50, 51, 52, 53, 54, 44, 55, 39, 56, 57, 58, 35, 59, 13, 60, 61, 62, 63, 64, 75, 65, 66, 17, 18, 67, 68, 38, 19, 6, 69, 70, 20, 71, 72, 40, 3, 73, 74, 21, 23, 76, 29, 11, 31, 77, 78, 79, 83, 32, 80, 81, 82, 48]
    static let mangaDemographics = [
        42: "Josei",
        15: "Kids",
        41: "Seinen",
        25: "Shoujo",
        27: "Shounen"
    ]
    static let mangaDemographicKeys = [42, 15, 41, 25, 27]

    static let mediaTypeIcons = [
        "manga": "book.fill",
        "manhwa": "book.fill",
        "manhua": "book.fill",
        "4_koma_manga": "book.fill",
        "web_manga": "book.fill",
        "digital_manga": "book.fill",
        "one_shot": "book.pages.fill",
        "novel": "book.closed.fill",
        "web_novel": "book.closed.fill",
        "light_novel": "book.closed.fill",
        "visual_novel": "gamecontroller.fill",
        "game": "gamecontroller.fill",
        "card_game": "suit.spade.fill",
        "book": "book.fill",
        "picture_book": "book.fill",
        "radio": "radio.fill",
        "music": "music.note",
        "tv": "tv.fill",
        "ova": "tv.fill",
        "ona": "tv.fill",
        "movie": "movieclapper.fill",
        "special": "sparkles.tv.fill",
        "tv_special": "sparkles.tv.fill"
    ]

    static let ratings = [
        "g": "G - All ages",
        "pg": "PG - Children",
        "pg_13": "PG13 - Teens 13 & older",
        "r": "R (17+) - Violence & profanity",
        "r+": "R+ - Profanity & mild nudity",
        "rx": "Rx - Hentai"
    ]

    static let scoreLabels = [
        "0 - Not yet scored",
        "1 - Appalling",
        "2 - Horrible",
        "3 - Very bad",
        "4 - Bad",
        "5 - Average",
        "6 - Fine",
        "7 - Good",
        "8 - Very good",
        "9 - Great",
        "10 - Masterpiece"
    ]

    static let animeRankings: [RankingEnum] = [.all, .tv, .ova, .movie, .special, .bypopularity, .favorite]
    static let mangaRankings: [RankingEnum] = [.all, .manga, .lightnovels, .novels, .oneshots, .manhwa, .manhua, .bypopularity, .favorite]

    static let groupSorts: [SortEnum] = [.score, .members, .title, .startDate]
    static let stackSorts: [SortEnum] = [.restackCount, .entryCount, .title, .createdAt]
    static let seasonSorts: [SortEnum] = [.score, .members, .title, .startDate]

    static let animeStatuses: [StatusEnum] = [.none, .watching, .completed, .onHold, .dropped, .planToWatch]
    static let animeSorts: [SortEnum] = [.listScore, .listUpdatedAt, .animeTitle, .animeStartDate]
    static let mangaStatuses: [StatusEnum] = [.none, .reading, .completed, .onHold, .dropped, .planToRead]
    static let mangaSorts: [SortEnum] = [.listScore, .listUpdatedAt, .mangaTitle, .mangaStartDate]
}
