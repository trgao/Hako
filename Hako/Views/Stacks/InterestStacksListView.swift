//
//  InterestStacksListView.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import SwiftUI

struct InterestStacksListView: View {
    @EnvironmentObject private var settings: SettingsManager
    @StateObject private var controller = InterestStacksListViewController()
    @State private var isInit = false
    @State private var isRefresh = false
    @State private var searchText = ""
    @State private var previousSearch = ""
    @State private var searchTask: Task<Void, Never>?

    private var nothingFoundView: some View {
        ContentUnavailableView("No results", systemImage: "magnifyingglass")
            .frame(maxWidth: .infinity, minHeight: 200)
    }

    var body: some View {
        ZStack {
            if !isRefresh && controller.loadingState == .loading {
                List {
                    LoadingList(showImage: false)
                }
                .disabled(true)
            } else {
                if controller.type == .anime {
                    if controller.loadingState == .error && controller.animeItems.isEmpty {
                        ErrorView(refresh: { await controller.refresh() })
                    } else {
                        List {
                            if controller.animeItems.isEmpty {
                                nothingFoundView
                            } else {
                                ForEach(Array(controller.animeItems.enumerated()), id: \.1.id) { index, stack in
                                    NavigationLink(value: Route.stack(stack)) {
                                        VStack(alignment: .leading) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(stack.title)
                                                    .font(.headline)
                                                    .multilineTextAlignment(.leading)
                                                if let username = stack.authorUsername {
                                                    Text("by \(username)")
                                                        .font(.footnote)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                            Text("\(stack.entryCount.formatted()) entries ・ \(stack.restackCount.formatted()) restacks")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                        }
                                    }
                                    .onAppear {
                                        Task {
                                            await controller.loadMoreIfNeeded(index: index)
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
                        .id("animestacks:\(controller.animeSort)") // To reset list to top position whenever sort is changed
                    }
                } else if controller.type == .manga {
                    if controller.loadingState == .error && controller.mangaItems.isEmpty {
                        ErrorView(refresh: { await controller.refresh() })
                    } else {
                        List {
                            if controller.mangaItems.isEmpty {
                                nothingFoundView
                            } else {
                                ForEach(Array(controller.mangaItems.enumerated()), id: \.1.id) { index, stack in
                                    NavigationLink(value: Route.stack(stack)) {
                                        VStack(alignment: .leading, spacing: 10) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(stack.title)
                                                    .font(.headline)
                                                    .multilineTextAlignment(.leading)
                                                if let username = stack.authorUsername {
                                                    Text("by \(username)")
                                                        .font(.footnote)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                            Text("\(stack.entryCount.formatted()) entries ・ \(stack.restackCount.formatted()) restacks")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                        }
                                    }
                                    .onAppear {
                                        Task {
                                            await controller.loadMoreIfNeeded(index: index)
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
                        .id("mangastacks:\(controller.mangaSort)") // To reset list to top position whenever sort is changed
                    }
                }
                if isRefresh {
                    LoadingView()
                }
            }
        }
        .navigationTitle("Interest stacks")
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
        .task(id: searchText) {
            if searchText != previousSearch {
                controller.loadingState = .loading
                await controller.queryChannel.send(searchText)
                previousSearch = searchText
            }
        }
        .task {
            for await query in controller.queryChannel.debounce(for: .seconds(0.35)) {
                searchTask?.cancel()
                searchTask = Task {
                    controller.search = query
                    controller.animeItems = []
                    controller.mangaItems = []
                    await controller.refresh(true)
                }
            }
        }
        .onChange(of: controller.animeSort) {
            if isInit {
                Task {
                    await controller.refresh(true)
                }
            }
        }
        .onChange(of: controller.mangaSort) {
            if isInit {
                Task {
                    await controller.refresh(true)
                }
            }
        }
        .refreshable {
            isRefresh = true
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Sort", selection: controller.type == .anime ? $controller.animeSort : $controller.mangaSort) {
                        ForEach(Constants.stackSorts, id: \.self) { sort in
                            Label(sort.toString(), systemImage: sort.toIcon()).tag(sort)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsVisibility(.visible)
                } label: {
                    Label("Menu", systemImage: "arrow.up.arrow.down.circle").labelStyle(.iconOnly)
                }
                .disabled(controller.isLoading())
            }
            ToolbarItem(placement: .topBarTrailing) {
                AnimeMangaToggle(type: $controller.type, isLoading: controller.isLoading())
                    .onChange(of: controller.type) {
                        if controller.isItemsEmpty() {
                            // Loading state is changed here to prevent brief flickering of nothing found view
                            controller.loadingState = .loading
                            Task {
                                await controller.refresh(true)
                            }
                        }
                    }
            }
        }
        .task(id: isRefresh) {
            if !isInit {
                controller.animeSort = settings.getAnimeStackSort()
                controller.mangaSort = settings.getMangaStackSort()
            }
            if controller.isItemsEmpty() || isRefresh {
                await controller.refresh()
                isRefresh = false
            }
            isInit = true
        }
    }
}
