//
//  SeasonsViewController.swift
//  Hako
//
//  Created by Gao Tianrun on 1/5/24.
//

import Foundation

@MainActor
class SeasonsViewController: ObservableObject {
    // Winter season variables
    @Published var winterItems: [MALListAnime] = []
    @Published var winterContinuingItems: [MALListAnime] = []
    @Published var isWinterUnreleased = false

    // Spring season variables
    @Published var springItems: [MALListAnime] = []
    @Published var springContinuingItems: [MALListAnime] = []
    @Published var isSpringUnreleased = false

    // Summer season variables
    @Published var summerItems: [MALListAnime] = []
    @Published var summerContinuingItems: [MALListAnime] = []
    @Published var isSummerUnreleased = false

    // Fall season variables
    @Published var fallItems: [MALListAnime] = []
    @Published var fallContinuingItems: [MALListAnime] = []
    @Published var isFallUnreleased = false

    // Common variables
    @Published var season = Constants.currentSeason
    @Published var year = Constants.currentYear
    @Published var loadingState: LoadingEnum = .loading
    @Published var sort: SortEnum = .noOfUsers
    private let networker = NetworkManager.shared

    private func comparator(for sort: SortEnum) -> any SortComparator<MALListAnime> {
        switch sort {
        case .score:
            return KeyPathComparator(\.node.mean, order: .reverse)
        case .title:
            return KeyPathComparator(\.node.title)
        case .startDate:
            return KeyPathComparator(\.node.startDate, order: .reverse)
        default: return KeyPathComparator(\.node.numListUsers, order: .reverse)
        }
    }

    // Check if the anime list for the current season is empty
    func isSeasonEmpty() -> Bool {
        return (season == .winter && winterItems.isEmpty && winterContinuingItems.isEmpty) || (season == .spring && springItems.isEmpty && springContinuingItems.isEmpty) || (season == .summer && summerItems.isEmpty && summerContinuingItems.isEmpty) || (season == .fall && fallItems.isEmpty && fallContinuingItems.isEmpty)
    }

    // Check if the current season is unreleased
    func isSeasonUnreleased() -> Bool {
        return (season == .winter && isWinterUnreleased) || (season == .spring && isSpringUnreleased) || (season == .summer && isSummerUnreleased) || (season == .fall && isFallUnreleased)
    }

    // Check if the current anime list should be refreshed
    func shouldRefresh() -> Bool {
        return isSeasonEmpty() && !isSeasonUnreleased()
    }

    // Refresh the current season list
    func refresh(_ clear: Bool = false) async {
        // Reset all lists if need to clear (to change year)
        if clear {
            winterItems = []
            winterContinuingItems = []
            isWinterUnreleased = false

            springItems = []
            springContinuingItems = []
            isSpringUnreleased = false

            summerItems = []
            summerContinuingItems = []
            isSummerUnreleased = false

            fallItems = []
            fallContinuingItems = []
            isFallUnreleased = false
        }

        loadingState = .loading
        // Capture current season and year
        let season = season
        let year = year

        do {
            var initialList = try await networker.getSeasonAnimeList(season: season, year: year, page: 1)

            // Anime seasons have never exceeded 500 items, so this is just in case
            var hasMore = initialList.count == 500
            var page = 2
            while hasMore {
                let nextPageList = try await networker.getSeasonAnimeList(season: season, year: year, page: page)
                initialList.append(contentsOf: nextPageList)
                hasMore = nextPageList.count == 500
                page += 1
            }

            let animeList = initialList.filter { $0.node.rating != "rx" && $0.node.mediaType != "music" && $0.node.mediaType != "pv" }
            if season == .winter {
                winterItems = animeList.filter { $0.node.startSeason?.season == season && $0.node.startSeason?.year == year }.sorted(using: comparator(for: sort))
                winterContinuingItems = animeList.filter { $0.node.startSeason?.season != season || $0.node.startSeason?.year != year }.sorted(using: comparator(for: sort))
            } else if season == .spring {
                springItems = animeList.filter { $0.node.startSeason?.season == season && $0.node.startSeason?.year == year }.sorted(using: comparator(for: sort))
                springContinuingItems = animeList.filter { $0.node.startSeason?.season != season || $0.node.startSeason?.year != year }.sorted(using: comparator(for: sort))
            } else if season == .summer {
                summerItems = animeList.filter { $0.node.startSeason?.season == season && $0.node.startSeason?.year == year }.sorted(using: comparator(for: sort))
                summerContinuingItems = animeList.filter { $0.node.startSeason?.season != season || $0.node.startSeason?.year != year }.sorted(using: comparator(for: sort))
            } else if season == .fall {
                fallItems = animeList.filter { $0.node.startSeason?.season == season && $0.node.startSeason?.year == year }.sorted(using: comparator(for: sort))
                fallContinuingItems = animeList.filter { $0.node.startSeason?.season != season || $0.node.startSeason?.year != year }.sorted(using: comparator(for: sort))
            }
            sortItems()
            loadingState = .idle
        } catch {
            // If 404 not found, usually means the season still has not been released yet
            // Ignore cancellation error, from deeplinking to another year and season
            if case NetworkError.notFound = error {
                if season == .winter {
                    isWinterUnreleased = true
                } else if season == .spring {
                    isSpringUnreleased = true
                } else if season == .summer {
                    isSummerUnreleased = true
                } else if season == .fall {
                    isFallUnreleased = true
                }
                loadingState = .idle
            } else if !Task.isCancelled && !(error is CancellationError) {
                loadingState = .error
            }
        }
    }

    func sortItems() {
        winterItems = winterItems.sorted(using: comparator(for: sort))
        winterContinuingItems = winterContinuingItems.sorted(using: comparator(for: sort))

        springItems = springItems.sorted(using: comparator(for: sort))
        springContinuingItems = springContinuingItems.sorted(using: comparator(for: sort))

        summerItems = summerItems.sorted(using: comparator(for: sort))
        summerContinuingItems = summerContinuingItems.sorted(using: comparator(for: sort))

        fallItems = fallItems.sorted(using: comparator(for: sort))
        fallContinuingItems = fallContinuingItems.sorted(using: comparator(for: sort))
    }
}
