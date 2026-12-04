//
//  RecentlyViewedItems.swift
//  Hako
//
//  Created by Gao Tianrun on 2/12/26.
//

import SwiftUI

struct RecentlyViewedItems: View {
    @EnvironmentObject private var settings: SettingsManager
    @State private var isEditing = false
    @State private var showClearConfirmation = false

    @ViewBuilder
    private func itemView(for item: ListItem) -> some View {
        if let anime = item.anime {
            AnimeGridItem(id: anime.id, title: anime.title, enTitle: anime.alternativeTitles?.en, jaTitle: anime.alternativeTitles?.ja, imageUrl: anime.mainPicture?.large, anime: anime, isRecentlyViewed: true)
        } else if let manga = item.manga {
            MangaGridItem(id: manga.id, title: manga.title, enTitle: manga.alternativeTitles?.en, jaTitle: manga.alternativeTitles?.ja, imageUrl: manga.mainPicture?.large, manga: manga, isRecentlyViewed: true)
        }
    }

    private func removeButton(for item: ListItem) -> some View {
        Button {
            withAnimation {
                settings.recentlyViewedItems.removeAll { $0.id == item.id }
            }
        } label: {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(.white, .gray)
                .background(Circle().fill(.background))
        }
        .buttonStyle(.plain)
        .offset(x: -4, y: -4)
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("Recently viewed").bold()
                Spacer()
                if !settings.recentlyViewedItems.isEmpty {
                    if isEditing {
                        Button("Clear") {
                            showClearConfirmation = true
                        }
                        .padding(.trailing, 10)
                    }
                    Button {
                        withAnimation {
                            isEditing.toggle()
                        }
                    } label: {
                        Image(systemName: isEditing ? "checkmark" : "pencil")
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 5)
            .padding(.horizontal, 27)
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(settings.recentlyViewedItems.reversed()) { item in
                        itemView(for: item)
                            .overlay(alignment: .topLeading) {
                                if isEditing {
                                    removeButton(for: item)
                                }
                            }
                    }
                }
                .padding(.horizontal, 17)
            }
            .scrollIndicators(.never)
            .scrollClipDisabled()
        }
        .padding(.vertical, 5)
        .onChange(of: settings.recentlyViewedItems.isEmpty) {
            if settings.recentlyViewedItems.isEmpty {
                isEditing = false
            }
        }
        .alert("Clear recently viewed items?", isPresented: $showClearConfirmation) {
            Button("Confirm") {
                withAnimation {
                    settings.recentlyViewedItems.removeAll()
                }
            }
            Button("Cancel", role: .cancel) {
                showClearConfirmation = false
            }
        }
    }
}
