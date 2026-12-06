//
//  ExploreViewController.swift
//  Hako
//
//  Created by Gao Tianrun on 29/5/24.
//

import Foundation
import AsyncAlgorithms

@MainActor
class ExploreViewController: ObservableObject {
    // Anime search list variables
    @Published var animeItems: [MALListAnime] = []
    @Published var isAnimeLoadingError = false

    // Manga search list variables
    @Published var mangaItems: [MALListManga] = []
    @Published var isMangaLoadingError = false

    // Character search list variables
    @Published var characterItems: [ThirdPartyListItem] = []
    @Published var isCharacterLoadingError = false

    // Person search list variables
    @Published var personItems: [ThirdPartyListItem] = []
    @Published var isPersonLoadingError = false

    // Explore page carousel variables
    @Published var animeSuggestions: [MALListAnime] = []
    @Published var trendingAnime: [MALListAnime] = []
    @Published var topAiringAnime: [MALListAnime] = []
    @Published var topUpcomingAnime: [MALListAnime] = []
    @Published var newlyAddedAnime: [ThirdPartyListItem] = []
    @Published var newlyAddedManga: [ThirdPartyListItem] = []

    @Published var suggestionsLoadingState: LoadingEnum = .loading
    @Published var trendingLoadingState: LoadingEnum = .loading
    @Published var airingLoadingState: LoadingEnum = .loading
    @Published var upcomingLoadingState: LoadingEnum = .loading
    @Published var newAnimeLoadingState: LoadingEnum = .loading
    @Published var newMangaLoadingState: LoadingEnum = .loading

    // Common variables
    @Published var type: SearchEnum = .anime
    @Published var isSearchLoading = false
    @Published var isRefreshLoading = false
    private let networker = NetworkManager.shared
    let queryChannel = AsyncChannel<String>()

    func refreshExplore() async {
        suggestionsLoadingState = .loading
        airingLoadingState = .loading
        upcomingLoadingState = .loading
        newAnimeLoadingState = .loading
        newMangaLoadingState = .loading

        await loadAnimeSuggestions()
        await loadTopAiringAnime()
        await loadTopUpcomingAnime()
        await loadNewlyAddedAnime()
        await loadNewlyAddedManga()
    }

    func loadAnimeSuggestions() async {
        guard networker.isSignedIn && animeSuggestions.isEmpty else {
            suggestionsLoadingState = .idle
            return
        }

        suggestionsLoadingState = .loading
        do {
            animeSuggestions = try await networker.getUserAnimeSuggestionList()
            suggestionsLoadingState = .idle
        } catch {
            suggestionsLoadingState = .error
        }
    }

    func loadTrendingAnime() async {
        guard trendingAnime.isEmpty else {
            trendingLoadingState = .idle
            return
        }

        trendingLoadingState = .loading
        do {
            trendingAnime = try await networker.getAnimeTrendingList()
            trendingLoadingState = .idle
        } catch {
            trendingLoadingState = .error
        }
    }

    func loadTopAiringAnime() async {
        guard topAiringAnime.isEmpty else {
            airingLoadingState = .idle
            return
        }

        airingLoadingState = .loading
        do {
            topAiringAnime = try await networker.getAnimeTopAiringList()
            airingLoadingState = .idle
        } catch {
            airingLoadingState = .error
        }
    }

    func loadTopUpcomingAnime() async {
        guard topUpcomingAnime.isEmpty else {
            upcomingLoadingState = .idle
            return
        }

        upcomingLoadingState = .loading
        do {
            topUpcomingAnime = try await networker.getAnimeTopUpcomingList()
            upcomingLoadingState = .idle
        } catch {
            upcomingLoadingState = .error
        }
    }

    func loadNewlyAddedAnime() async {
        guard newlyAddedAnime.isEmpty else {
            newAnimeLoadingState = .idle
            return
        }

        newAnimeLoadingState = .loading
        do {
            let animeList = try await networker.getAnimeNewlyAddedList()
            newlyAddedAnime = Array(animeList.filter { $0.type?.lowercased() != "music" && $0.type?.lowercased() != "pv" && $0.type?.lowercased() != "cm" }.prefix(10))
            newAnimeLoadingState = .idle
        } catch {
            newAnimeLoadingState = .error
        }
    }

    func loadNewlyAddedManga() async {
        guard newlyAddedManga.isEmpty else {
            newMangaLoadingState = .idle
            return
        }

        newMangaLoadingState = .loading
        do {
            let mangaList = try await networker.getMangaNewlyAddedList()
            newlyAddedManga = Array(mangaList.prefix(10))
            newMangaLoadingState = .idle
        } catch {
            newMangaLoadingState = .error
        }
    }

    // Search for the anime/manga/character/person with query
    func search(query: String) async {
        guard query.count > 2 else {
            animeItems = []
            mangaItems = []
            characterItems = []
            personItems = []
            isSearchLoading = false
            return
        }

        await searchAnime(query: query)
        await searchManga(query: query)
        await searchCharacters(query: query)
        await searchPeople(query: query)

        // Only stop loading when all api calls are completely finished
        if !Task.isCancelled {
            isSearchLoading = false
        }
    }

    func resetSearch() {
        animeItems = []
        mangaItems = []
        characterItems = []
        personItems = []
        isAnimeLoadingError = false
        isMangaLoadingError = false
        isCharacterLoadingError = false
        isPersonLoadingError = false
        isSearchLoading = false
        isRefreshLoading = false
    }

    func refreshSearch(query: String) async {
        guard query.count > 2 && (!animeItems.isEmpty || !mangaItems.isEmpty) else {
            return
        }
        isRefreshLoading = true
        await searchAnime(query: query)
        await searchManga(query: query)
        isRefreshLoading = false
    }

    func searchAnime(query: String) async {
        isAnimeLoadingError = false
        do {
            self.animeItems = try await networker.searchAnime(anime: query)
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                isAnimeLoadingError = true
            }
        }
    }

    func searchManga(query: String) async {
        isMangaLoadingError = false
        do {
            self.mangaItems = try await networker.searchManga(manga: query)
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                isMangaLoadingError = true
            }
        }
    }

    func searchCharacters(query: String) async {
        isCharacterLoadingError = false
        do {
            self.characterItems = try await networker.searchCharacters(character: query)
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                isCharacterLoadingError = true
            }
        }
    }

    func searchPeople(query: String) async {
        isPersonLoadingError = false
        do {
            self.personItems = try await networker.searchPeople(person: query)
        } catch {
            if !Task.isCancelled && !(error is CancellationError) {
                isPersonLoadingError = true
            }
        }
    }
}
