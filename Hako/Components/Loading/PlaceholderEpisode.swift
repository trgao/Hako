//
//  PlaceholderEpisode.swift
//  Hako
//
//  Created by Gao Tianrun on 7/7/26.
//

import SwiftUI

struct PlaceholderEpisode: View {
    @Environment(\.screenSize) private var screenSize
    private let isLoading: Bool

    init(isLoading: Bool = true) {
        self.isLoading = isLoading
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("placeholderplaceholder")
            Text("placeholder")
                .foregroundStyle(.secondary)
                .font(.footnote)
            Text("placeholder")
                .foregroundStyle(.secondary)
                .font(.footnote)
            HStack {
                TagItem(text: "Recap")
                Spacer()
                Label("Forum", systemImage: "bubble.left.and.bubble.right.fill")
            }
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(20)
        .frame(width: min(450, screenSize.width - 34), alignment: .center)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        .skeleton(isLoading)
    }
}
