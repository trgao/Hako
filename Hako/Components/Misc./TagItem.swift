//
//  TagItem.swift
//  Hako
//
//  Created by Gao Tianrun on 27/3/26.
//

import SwiftUI

struct TagItem: View {
    @EnvironmentObject private var settings: SettingsManager
    private let text: String
    private let systemImage: String?

    init(text: String, systemImage: String? = nil) {
        self.text = text
        self.systemImage = systemImage
    }

    private var background: Color {
        switch text {
        case "Recommended": .green
        case "Not Recommended": .red
        case "Mixed Feelings": .gray
        case "Spoiler": .yellow
        default: settings.getAccentColor()
        }
    }

    var body: some View {
        Group {
            if let systemImage {
                Label(text, systemImage: systemImage)
            } else {
                Text(text)
            }
        }
        .font(.footnote)
        .foregroundStyle(background.contrastingTextColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(background, in: .rect(cornerRadius: 10))
    }
}
