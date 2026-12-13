//
//  PlaceholderChapter.swift
//  Hako
//
//  Created by Gao Tianrun on 30/10/26.
//

import SwiftUI

struct PlaceholderChapter: View {
    @Environment(\.screenSize) private var screenSize
    private let isLoading: Bool

    init(isLoading: Bool = true) {
        self.isLoading = isLoading
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("placeholderplaceholderplaceholderplaceholderplaceholder")
            HStack {
                Spacer()
                Label("Forum", systemImage: "bubble.left.and.bubble.right.fill")
            }
        }
        .frame(maxHeight: .infinity, alignment: .center)
        .padding(20)
        .frame(width: min(450, screenSize.width - 34), alignment: .center)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        .shadow(radius: 0.5)
        .skeleton(isLoading)
    }
}
