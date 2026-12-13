//
//  Favourites.swift
//  Hako
//
//  Created by Gao Tianrun on 16/6/25.
//

import SwiftUI

struct Favourites: View {
    private var favorites: Int?

    init(favorites: Int?) {
        self.favorites = favorites
    }

    var body: some View {
        if let favorites {
            Label("\(favorites) favorites", systemImage: "heart.fill")
                .labelStyle(.iconTint(.red))
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
        }
    }
}
