//
//  ChaptersListView.swift
//  Hako
//
//  Created by Gao Tianrun on 15/10/26.
//

import SwiftUI

struct ChaptersListView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var settings: SettingsManager
    @StateObject private var controller: SimplePaginatedController<Chapter>
    @State private var isRefresh = false

    init(id: Int) {
        self._controller = StateObject(wrappedValue: SimplePaginatedController { page in
            try await NetworkManager.shared.getMangaChaptersList(id: id, page: page)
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
                        ForEach(controller.items) { chapter in
                            VStack(alignment: .leading) {
                                Text(chapter.title)
                                HStack {
                                    Spacer()
                                    if let url = chapter.url {
                                        Link(destination: URL(string: url)!) {
                                            HStack {
                                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                                if let comments = chapter.comments {
                                                    Text("\(comments)")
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
                            .onAppear {
                                Task {
                                    await controller.loadMoreIfNeeded(current: chapter)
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
        .navigationTitle("Chapters")
    }
}
