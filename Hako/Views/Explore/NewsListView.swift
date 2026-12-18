//
//  NewsListView.swift
//  Hako
//
//  Created by Gao Tianrun on 1/12/25.
//

import SwiftUI
import FeedKit

struct NewsListView: View {
    @EnvironmentObject private var settings: SettingsManager
    @State private var news: [RSSFeedItem] = []
    @State private var loadingState: LoadingEnum = .loading
    @State private var isRefresh = false
    private let networker = NetworkManager.shared

    func refresh() async {
        loadingState = .loading
        do {
            let news = try await networker.getNews() ?? []
            self.news = news
            loadingState = .idle
        } catch {
            loadingState = .error
        }
    }

    var body: some View {
        ZStack {
            if loadingState == .error && news.isEmpty {
                ErrorView(refresh: refresh)
            } else {
                List {
                    if loadingState == .loading && news.isEmpty {
                        LoadingList()
                    } else {
                        ForEach(news.filter { URL(string: $0.link ?? "") != nil }, id: \.hashValue) { item in
                            if let link = item.link, let url = URL(string: link) {
                                Link(destination: url) {
                                    HStack {
                                        ImageFrame(id: "news\(item.hashValue)", imageUrl: item.media?.thumbnails?.first?.text, imageSize: Constants.listImageSize)
                                        VStack(alignment: .leading) {
                                            Text(item.title ?? "")
                                                .lineLimit(settings.getLineLimit())
                                                .bold()
                                                .foregroundStyle(Color.primary)
                                            Text(item.pubDate?.toString() ?? "")
                                                .foregroundStyle(Color.secondary)
                                                .font(.footnote)
                                                .padding(.top, 1)
                                        }
                                        .padding(5)
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .font(.footnote.weight(.semibold))
                                            .foregroundStyle(Color.secondary)
                                    }
                                    .padding(5)
                                    .contextMenu {
                                        ShareLink(item: url) {
                                            Label("Share", systemImage: "square.and.arrow.up")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .disabled(loadingState == .loading && news.isEmpty)
                .refreshable {
                    isRefresh = true
                }
                .task(id: isRefresh) {
                    if news.isEmpty || isRefresh {
                        await refresh()
                        isRefresh = false
                    }
                }
                if isRefresh {
                    LoadingView()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("News")
    }
}
