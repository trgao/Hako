//
//  EpisodesListView.swift
//  Hako
//
//  Created by Gao Tianrun on 7/7/26.
//

import SwiftUI

struct EpisodesListView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var settings: SettingsManager
    @StateObject private var controller: SimplePaginatedController<Episode>
    @State private var isRefresh = false

    init(id: Int) {
        self._controller = StateObject(wrappedValue: SimplePaginatedController { page in
            try await NetworkManager.shared.getAnimeEpisodesList(id: id, page: page)
        })
    }

    var body: some View {
        ZStack {
            if controller.loadingState == .error && controller.items.isEmpty {
                ErrorView(refresh: controller.refresh)
            } else {
                List {
                    if controller.loadingState == .loading && controller.items.isEmpty {
                        LoadingList(showImage: false)
                    } else {
                        ForEach(controller.items) { episode in
                            NavigationLink(value: Route.episode(episode)) {
                                VStack(alignment: .leading) {
                                    let title = settings.getTitle(romaji: episode.titleRomanji, english: episode.title, native: episode.titleJapanese)
                                    Text("#\(episode.id): \(title.isEmpty ? "Episode \(episode.id)" : title)")
                                    if let aired = episode.aired {
                                        Text("Aired on \(aired.toString())")
                                            .opacity(0.7)
                                            .font(.footnote)
                                    }
                                    Text("\(episode.score == nil ? "N/A" : "\(episode.score! * 2)") ⭐, \(episode.duration == nil || episode.duration == 0 ? "?" : "\(episode.duration! / 60)") mins")
                                        .opacity(0.7)
                                        .font(.footnote)
                                    HStack {
                                        if let recap = episode.recap, recap {
                                            TagItem(text: "Recap")
                                        }
                                        if let filler = episode.filler, filler {
                                            TagItem(text: "Filler")
                                        }
                                        Spacer()
                                        if let url = episode.forumUrl {
                                            Link(destination: URL(string: url)!) {
                                                HStack {
                                                    Image(systemName: "bubble.left.and.bubble.right.fill")
                                                    if let replies = episode.replies {
                                                        Text("\(replies)")
                                                    }
                                                }
                                                .foregroundStyle(settings.getAccentColor())
                                                .font(.subheadline)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.vertical, 3)
                                }
                            }
                            .buttonStyle(.plain)
                            .onAppear {
                                Task {
                                    await controller.loadMoreIfNeeded(current: episode)
                                }
                            }
                        }
                        if controller.loadingState == .paginating {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                        }
                    }
                }
                .disabled(controller.loadingState == .loading && controller.items.isEmpty)
                .refreshable {
                    isRefresh = true
                }
                .task(id: isRefresh) {
                    if controller.items.isEmpty || isRefresh {
                        await controller.refresh()
                        isRefresh = false
                    }
                }
                if isRefresh {
                    LoadingView()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Episodes")
    }
}
