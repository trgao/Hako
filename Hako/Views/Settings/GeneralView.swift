//
//  GeneralView.swift
//  Hako
//
//  Created by Gao Tianrun on 20/11/24.
//

import SwiftUI

struct GeneralView: View {
    @EnvironmentObject private var settings: SettingsManager
    @ObservedObject private var networker = NetworkManager.shared
    @State private var cacheSizeString = ""
    private let cacheManager = CacheManager.shared

    var body: some View {
        List {
            Section("General") {
                PickerRow(title: "Preferred title language", selection: $settings.preferredTitleLanguage, labels: ["Romaji", "English", "Native"], description: settings.preferredTitleLanguage == 0 ? nil : "Some titles might still reflect romaji because of limitations from API and data sources, names are also not changed because of the same reasons")
                Toggle(isOn: $settings.openLastClosedTab) {
                    Text("Open app with last closed tab")
                }
                if !settings.openLastClosedTab {
                    PickerRow(title: "Default tab", selection: $settings.defaultView, labels: [settings.replaceTopWithSchedule ? "Schedule" : "Top", "Seasons", "Explore", settings.useWithoutAccount ? "" : "My list"])
                }
                Toggle(isOn: $settings.replaceTopWithSchedule) {
                    Text("Replace top tab with schedule tab")
                }
                if !networker.isSignedIn {
                    Toggle(isOn: $settings.useWithoutAccount) {
                        Text("Use app without account")
                        Text("It will hide the login button and My list tab")
                    }
                    .onChange(of: settings.useWithoutAccount) {
                        if settings.useWithoutAccount && settings.defaultView == 3 {
                            settings.defaultView = 0
                        }
                    }
                }
                if !ProcessInfo.processInfo.isMacCatalystApp {
                    Toggle(isOn: $settings.safariInApp) {
                        Text("Open links in app")
                    }
                }
            }
            if !ProcessInfo.processInfo.isMacCatalystApp {
                Section("Privacy") {
                    Toggle(isOn: $settings.useFaceID) {
                        Text("Use Face ID to lock app")
                    }
                }
            }
            if networker.isSignedIn {
                Section("Fade items on my list") {
                    Toggle(isOn: $settings.defaultFadeAnime) {
                        Text("Fade anime on my list by default")
                    }
                    Toggle(isOn: $settings.defaultFadeManga) {
                        Text("Fade manga on my list by default")
                    }
                }
            }
            Section("Top") {
                let animeRankings = Constants.animeRankings.map { $0.toString() }
                let mangaRankings = Constants.mangaRankings.map { $0.toString() }
                PickerRow(title: "Default anime ranking", selection: $settings.defaultAnimeRanking, labels: animeRankings)
                PickerRow(title: "Default manga ranking", selection: $settings.defaultMangaRanking, labels: mangaRankings)
            }
            Section("Seasons") {
                let seasonSorts = Constants.seasonSorts.map { $0.toString() }
                PickerRow(title: "Default season sort", selection: $settings.defaultSeasonSort, labels: seasonSorts)
            }
            Section("User list") {
                Toggle(isOn: $settings.useStatusTabBar) {
                    Text("Use list status tab bar")
                    Text(settings.useStatusTabBar ?  "You can change user list status from the tab bar at the bottom of the page" : "You can change user list status from the menu icon in the navigation bar")
                }

                let animeStatuses = Constants.animeStatuses.map { $0.toString() }
                let animeSorts = Constants.animeSorts.map { $0.toString() }
                PickerRow(title: "Default anime status", selection: $settings.defaultAnimeStatus, labels: animeStatuses)
                PickerRow(title: "Default anime sort", selection: $settings.defaultAnimeSort, labels: animeSorts)

                let mangaStatuses = Constants.mangaStatuses.map { $0.toString() }
                let mangaSorts = Constants.mangaSorts.map { $0.toString() }
                PickerRow(title: "Default manga status", selection: $settings.defaultMangaStatus, labels: mangaStatuses)
                PickerRow(title: "Default manga sort", selection: $settings.defaultMangaSort, labels: mangaSorts)

                if networker.isSignedIn {
                    Toggle(isOn: $settings.useSwipeActions) {
                        Text("Allow swipe actions")
                        Text("Swipe left or right on items in My list tab to increase or decrease episodes watched and \(settings.mangaReadProgress == 0 ? "chapters" : "volumes") read")
                    }
                    Toggle(isOn: $settings.swipeActionAutoComplete) {
                        Text("Allow swipe actions to auto complete")
                        Text("Swiping right on items with 1 episode or \(settings.mangaReadProgress == 0 ? "chapter" : "volume") left will automatically change its status to completed")
                    }
                    PickerRow(title: "Manga read progress", selection: $settings.mangaReadProgress, labels: ["Chapters", "Volumes"])
                }
            }
            Section {
                let groupSorts = Constants.groupSorts.map { $0.toString() }
                PickerRow(title: "Default sort", selection: $settings.defaultGroupSort, labels: groupSorts)
            } header: {
                Text("Group")
            } footer: {
                Text("This is the default sort for anime or manga grid view for genres, studios or magazines")
            }
            Section("Stacks") {
                let stackSorts = Constants.stackSorts.map { $0.toString() }
                PickerRow(title: "Default anime sort", selection: $settings.defaultAnimeStackSort, labels: stackSorts)
                PickerRow(title: "Default manga sort", selection: $settings.defaultMangaStackSort, labels: stackSorts)
            }
            if networker.isSignedIn {
                Section("Edit") {
                    Toggle(isOn: $settings.autofillStartDate) {
                        Text("Autofill start date")
                        Text("Autofill start date when an anime is changed to watching or a manga is changed to reading")
                    }
                    Toggle(isOn: $settings.autofillEndDate) {
                        Text("Autofill end date")
                        Text("Autofill end date when an anime or a manga is changed to completed")
                    }
                }
            }
            Section {
                Button("Clear cache", role: .destructive) {
                    Task {
                        await cacheManager.clearCache()
                        cacheSizeString = "0 KB"
                    }
                }
            } footer: {
                Text("Cache size: \(cacheSizeString)")
                    .padding(.bottom, 10)
            }
        }
        .navigationTitle("General")
        .task {
            cacheSizeString = await cacheManager.calculateCacheSize()
        }
    }
}
