//
//  SettingsManager.swift
//  Hako
//
//  Created by Gao Tianrun on 1/5/24.
//

import SwiftUI

@MainActor
class SettingsManager: ObservableObject {
    @AppStorage("recentlyViewedItems") var recentlyViewedItems: [ListItem] = []

    // General
    @AppStorage("preferredTitleLanguage") var preferredTitleLanguage = 0
    @AppStorage("openLastClosedTab") var openLastClosedTab = false
    @AppStorage("savedTab") var savedTab = 0
    @AppStorage("defaultView") var defaultView = 0
    @AppStorage("replaceTopWithSchedule") var replaceTopWithSchedule = false
    @AppStorage("useWithoutAccount") var useWithoutAccount = false
    @AppStorage("safariInApp") var safariInApp = true

    @AppStorage("useFaceID") var useFaceID = false

    @AppStorage("defaultFadeAnime") var defaultFadeAnime = false
    @AppStorage("defaultFadeManga") var defaultFadeManga = false

    @AppStorage("defaultAnimeRanking") var defaultAnimeRanking = 0
    @AppStorage("defaultMangaRanking") var defaultMangaRanking = 0

    @AppStorage("defaultSeasonSort") var defaultSeasonSort = 1

    @AppStorage("useStatusTabBar") var useStatusTabBar = true
    @AppStorage("defaultAnimeStatus") var defaultAnimeStatus = 1
    @AppStorage("defaultAnimeSort") var defaultAnimeSort = 2
    @AppStorage("defaultMangaStatus") var defaultMangaStatus = 1
    @AppStorage("defaultMangaSort") var defaultMangaSort = 2
    @AppStorage("useSwipeActions") var useSwipeActions = true
    @AppStorage("swipeActionAutoComplete") var swipeActionAutoComplete = true
    @AppStorage("mangaReadProgress") var mangaReadProgress = 0

    @AppStorage("defaultGroupSort") var defaultGroupSort = 1

    @AppStorage("defaultAnimeStackSort") var defaultAnimeStackSort = 0
    @AppStorage("defaultMangaStackSort") var defaultMangaStackSort = 0

    @AppStorage("autofillStartDate") var autofillStartDate = true
    @AppStorage("autofillEndDate") var autofillEndDate = true

    // Appearance
    @AppStorage("colorScheme") var colorScheme = 0
    @AppStorage("accentColor") var accentColor = 0

    @AppStorage("translucentBackground") var translucentBackground = true
    @AppStorage("dynamicType") var dynamicType = true

    @AppStorage("truncateTitle") var truncate = false
    @AppStorage("lineLimit") var lineLimit = 1

    // Customise
    @AppStorage("hideSchedule") var hideSchedule = false
    @AppStorage("hideContinuingSeries") var hideContinuingSeries = false

    @AppStorage("exploreItems") var exploreItems: [String] = Constants.exploreItems
    @AppStorage("hideRandom") var hideRandom = false
    @AppStorage("hideRecentlyViewed") var hideRecentlyViewed = false
    @AppStorage("hideAnimeForYou") var hideAnimeForYou = false
    @AppStorage("hideTopAiringAnime") var hideTopAiringAnime = false
    @AppStorage("hideTopUpcomingAnime") var hideTopUpcomingAnime = false
    @AppStorage("hideNewlyAddedAnime") var hideNewlyAddedAnime = false
    @AppStorage("hideNewlyAddedManga") var hideNewlyAddedManga = false

    @AppStorage("hideUserAnimeStatistics") var hideUserAnimeStatistics = false
    @AppStorage("hideUserMangaStatistics") var hideUserMangaStatistics = false
    @AppStorage("hideUserFavouriteAnime") var hideUserFavouriteAnime = false
    @AppStorage("hideUserFavouriteManga") var hideUserFavouriteManga = false
    @AppStorage("hideUserFavouriteCharacters") var hideUserFavouriteCharacters = false
    @AppStorage("hideUserFavouritePeople") var hideUserFavouritePeople = false

    @AppStorage("hideAnimeProgress") var hideAnimeProgress = false
    @AppStorage("hideAnimeInformation") var hideAnimeInformation = false
    @AppStorage("hideUpcoming") var hideUpcoming = false
    @AppStorage("hideTrailers") var hideTrailers = Locale.current.region?.identifier == "CN"
    @AppStorage("hideAnimeCharacters") var hideAnimeCharacters = false
    @AppStorage("hideStaffs") var hideStaffs = false
    @AppStorage("hideAnimeRelated") var hideAnimeRelated = false
    @AppStorage("hideAnimeRecommendations") var hideAnimeRecommendations = false
    @AppStorage("hideThemeSongs") var hideThemeSongs = false
    @AppStorage("hideThemeSongsSearch") var hideThemeSongsSearch = false
    @AppStorage("hideEpisodes") var hideEpisodes = false
    @AppStorage("hideAnimeReviews") var hideAnimeReviews = false

    @AppStorage("hideMangaProgress") var hideMangaProgress = false
    @AppStorage("hideMangaInformation") var hideMangaInformation = false
    @AppStorage("hideMangaCharacters") var hideMangaCharacters = false
    @AppStorage("hideAuthors") var hideAuthors = false
    @AppStorage("hideMangaRelated") var hideMangaRelated = false
    @AppStorage("hideMangaRecommendations") var hideMangaRecommendations = false
    @AppStorage("hideChapters") var hideChapters = false
    @AppStorage("hideMangaReviews") var hideMangaReviews = false

    // Clamp values in case any changed and broke things
    private func pick<T>(_ array: [T], _ index: Int) -> T {
        array[min(max(index, 0), array.count - 1)]
    }

    func getTitle(romaji: String?, english: String?, native: String?) -> String {
        if let title = english, !title.isEmpty && preferredTitleLanguage == 1 {
            return title
        } else if let title = native, !title.isEmpty && preferredTitleLanguage == 2 {
            return title
        } else {
            return romaji ?? ""
        }
    }

    func getAnimeRanking() -> RankingEnum {
        pick(Constants.animeRankings, defaultAnimeRanking)
    }

    func getMangaRanking() -> RankingEnum {
        pick(Constants.mangaRankings, defaultMangaRanking)
    }

    func getSeasonSort() -> SortEnum {
        pick(Constants.seasonSorts, defaultSeasonSort)
    }

    func getAnimeStatus() -> StatusEnum {
        pick(Constants.animeStatuses, defaultAnimeStatus)
    }

    func getAnimeSort() -> SortEnum {
        pick(Constants.animeSorts, defaultAnimeSort)
    }

    func getMangaStatus() -> StatusEnum {
        pick(Constants.mangaStatuses, defaultMangaStatus)
    }

    func getMangaSort() -> SortEnum {
        pick(Constants.mangaSorts, defaultMangaSort)
    }

    func getGroupSort() -> SortEnum {
        pick(Constants.groupSorts, defaultGroupSort)
    }

    func getAnimeStackSort() -> SortEnum {
        pick(Constants.stackSorts, defaultAnimeStackSort)
    }

    func getMangaStackSort() -> SortEnum {
        pick(Constants.stackSorts, defaultMangaStackSort)
    }

    func getLineLimit() -> Int? {
        return truncate ? lineLimit + 1 : nil
    }

    func getColorScheme() -> ColorScheme? {
        pick(Constants.colorSchemes, colorScheme)
    }

    func getAccentColor() -> Color {
        pick(Constants.accentColors, accentColor)
    }
}
