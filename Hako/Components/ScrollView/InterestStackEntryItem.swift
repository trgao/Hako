//
//  InterestStackEntryItem.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import SwiftUI

struct InterestStackEntryItem: View {
    @Environment(Router.self) private var router
    @State private var isPressed = false
    private let type: TypeEnum
    private let entry: InterestStackEntry

    init(type: TypeEnum, entry: InterestStackEntry) {
        self.type = type
        self.entry = entry
    }

    private var route: Route {
        type == .anime ? Route.anime(Anime(id: entry.id, title: entry.title, imageUrl: entry.images?.jpg?.largeImageUrl)) : Route.manga(Manga(id: entry.id, title: entry.title, imageUrl: entry.images?.jpg?.largeImageUrl))
    }

    private var subtitle: String {
        var parts: [String] = []
        if let year = entry.airedFromYear ?? entry.publishedFromYear {
            parts.append(String(year))
        }
        if let episodes = entry.episodes {
            parts.append("\(episodes) \(episodes == 1 ? "ep" : "eps")")
        } else if let volumes = entry.volumes {
            parts.append("\(volumes) \(volumes == 1 ? "vol" : "vols")")
        }
        return parts.joined(separator: " ・ ")
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .center, spacing: 10) {
                ImageFrame(id: "\(type)\(entry.id)", imageUrl: entry.images?.jpg?.largeImageUrl, imageSize: .small).padding(.trailing, 10)
                VStack(alignment: .leading) {
                    Text(entry.title)
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                    Group {
                        if let type = entry.type {
                            Text(type)
                        }
                        Text(subtitle)
                        if let score = entry.authorScore, score > 0 {
                            Label("\(score) ⭐", systemImage: "person.fill").bold()
                        }
                    }
                    .foregroundStyle(.secondary)
                    .font(.caption)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .bold()
                    .font(.caption)
                    .foregroundStyle(Color(.systemGray2))
            }
            .contentShape(.rect(cornerRadius: 10))
            .onTapGesture {
                isPressed = true
                router.push(route)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isPressed = false
                }
            }
            .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
                isPressed = pressing
            }) {}
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(isPressed ? Color(.systemGray4) : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
            .contentShape(.contextMenuPreview, .rect(cornerRadius: 10))
            .contextMenu {
                ShareLink(item: URL(string: "https://myanimelist.net/\(type)/\(entry.id)")!) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
            if let note = entry.note, !note.isEmpty {
                Text(note)
                    .font(.subheadline)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.tertiarySystemGroupedBackground), in: .rect(cornerRadius: 10))
                    .textSelection(.enabled)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
    }
}
