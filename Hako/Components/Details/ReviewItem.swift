//
//  ReviewItem.swift
//  Hako
//
//  Created by Gao Tianrun on 14/6/25.
//

import SwiftUI

struct ReviewItem: View {
    @State private var isSpoilerRevealed = false
    private let item: Review

    init(item: Review) {
        self.item = item
    }

    private var isSpoilerHidden: Bool {
        item.isSpoiler && !isSpoilerRevealed
    }

    var body: some View {
        NavigationLink(value: Route.review(item)) {
            VStack(alignment: .leading) {
                HStack {
                    if let username = item.user?.username {
                        NavigationLink(value: Route.userList(UserList(username: username))) {
                            HStack {
                                ImageFrame(id: "user\(username)", imageUrl: item.user?.images?.jpg?.imageUrl, imageSize: .reviewUser)
                                Text(username)
                            }
                        }
                    }
                    Spacer()
                    if let date = item.date {
                        Text(date.toString())
                    }
                }
                .font(.caption)
                .bold()
                .padding(.bottom, 5)
                HStack {
                    if let recommended = item.tags?.filter({ $0 == "Recommended" || $0 == "Not Recommended" || $0 == "Mixed Feelings" }).first {
                        TagItem(text: recommended)
                    }
                    if item.isSpoiler {
                        TagItem(text: "Spoiler", systemImage: "exclamationmark.triangle.fill")
                    }
                    Spacer()
                    if let score = item.score, score > 0 {
                        Text("\(score) ⭐").font(.footnote.bold())
                    }
                }
                if isSpoilerHidden {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isSpoilerRevealed = true
                        }
                    } label: {
                        Label("Show spoiler", systemImage: "eye")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                            .padding(.vertical, 14)
                            .background(Color.secondary.opacity(0.1), in: .rect(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                } else {
                    Text(item.review ?? "")
                        .multilineTextAlignment(.leading)
                        .lineLimit(5)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(20)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}
