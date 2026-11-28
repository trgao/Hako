//
//  GroupDetailsView.swift
//  Hako
//
//  Created by Gao Tianrun on 1/5/24.
//

import SwiftUI

struct GroupDetailsView: View {
    @Environment(\.screenRatio) private var screenRatio
    @EnvironmentObject private var settings: SettingsManager
    @StateObject private var controller: GroupDetailsViewController
    @State private var isInit = false
    @State private var isRefresh = false
    private let title: String?
    private let group: String
    private let id: Int
    private let type: TypeEnum

    init(title: String?, group: String, id: Int, type: TypeEnum) {
        self.title = title
        self.group = String(group.dropLast()) // Remove 's' from group
        self.id = id
        self.type = type
        self._controller = StateObject(wrappedValue: GroupDetailsViewController(group: group, id: id, type: type))
    }

    var body: some View {
        ZStack {
            if controller.items.isEmpty {
                if controller.loadingState == .loading {
                    LoadingGrid()
                } else if controller.loadingState == .error {
                    ErrorView(refresh: { await controller.refresh() })
                } else if controller.loadingState == .idle {
                    VStack {
                        Image(systemName: "text.page.fill")
                            .resizable()
                            .frame(width: 30, height: 40)
                            .padding(.bottom, 10)
                        Text("Page not found")
                            .bold()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150 * screenRatio), spacing: 5, alignment: .top)]) {
                        ForEach(Array(controller.items.enumerated()), id: \.1.id) { index, item in
                            if type == .anime {
                                AnimeGridItem(id: item.id, title: item.title, enTitle: item.titleEnglish, jaTitle: item.titleJapanese, imageUrl: item.images?.jpg?.largeImageUrl, anime: Anime(item: item))
                                    .onAppear {
                                        Task {
                                            await controller.loadMoreIfNeeded(index: index)
                                        }
                                    }
                            } else if type == .manga {
                                MangaGridItem(id: item.id, title: item.title, enTitle: item.titleEnglish, jaTitle: item.titleJapanese, imageUrl: item.images?.jpg?.largeImageUrl, manga: Manga(item: item))
                                    .onAppear {
                                        Task {
                                            await controller.loadMoreIfNeeded(index: index)
                                        }
                                    }
                            }
                        }
                    }
                    .padding(10)
                    if controller.loadingState == .paginating {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    }
                }
                .id("\(controller.sort)") // To reset scroll view to top position on sort change
                .refreshable {
                    isRefresh = true
                }
            }
            if isRefresh {
                LoadingView()
            }
        }
        .navigationBarTitleDisplayMode(.large)
        .navigationTitle(title ?? "")
        .task(id: isRefresh) {
            if !isInit {
                controller.sort = settings.getGroupSort()
            }
            if controller.items.isEmpty || isRefresh {
                await controller.refresh()
                isRefresh = false
            }
            isInit = true
        }
        .toolbar {
            Menu {
                Picker("Sort", selection: $controller.sort) {
                    ForEach(Constants.groupSorts, id: \.self) { sort in
                        Label(sort.toString(), systemImage: sort.toIcon())
                    }
                }
                .pickerStyle(.inline)
                .labelsVisibility(.visible)
            } label: {
                Label("Menu", systemImage: "arrow.up.arrow.down.circle").labelStyle(.iconOnly)
            }
            .disabled(controller.loadingState == .loading || controller.loadingState == .paginating)
            .onChange(of: controller.sort) {
                if isInit {
                    Task {
                        await controller.refresh(true)
                    }
                }
            }
            ShareLink(item: URL(string: "https://myanimelist.net/\(type.rawValue)/\(group)/\(id)")!) {
                Image(systemName: "square.and.arrow.up")
            }
        }
    }
}
