//
//  ReviewDetailsView.swift
//  Hako
//
//  Created by Gao Tianrun on 15/6/25.
//

import SwiftUI

struct ReviewDetailsView: View {
    @Environment(\.screenSize) private var screenSize
    private var item: Review

    init(item: Review) {
        self.item = item
    }

    var body: some View {
        ScrollView {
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
                if let text = item.review {
                    Text(text)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
                        .textSelection(.enabled)
                }
            }
            .padding(17)
        }
        .background {
            ImageFrame(id: "user\(item.user?.username ?? "")", imageUrl: item.user?.images?.jpg?.imageUrl, imageSize: .background)
        }
        .toolbar {
            ShareLink(item: URL(string: "https://myanimelist.net/reviews.php?id=\(item.id)")!) {
                Image(systemName: "square.and.arrow.up")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Review")
    }
}
