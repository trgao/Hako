//
//  CopySongButton.swift
//  Hako
//
//  Created by Gao Tianrun on 6/12/25.
//

import SwiftUI

struct CopySongButton: View {
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var settings: SettingsManager
    @State private var isCopied = false
    private let text: String

    private var spotifyURL: URL? {
        var spotifyComponents = URLComponents()
        spotifyComponents.scheme = "spotify"
        spotifyComponents.host = "search"
        spotifyComponents.path = "/\(text)"
        return spotifyComponents.url
    }

    private var appleMusicURL: URL? {
        var appleMusicComponents = URLComponents()
        appleMusicComponents.scheme = "https"
        appleMusicComponents.host = "music.apple.com"
        appleMusicComponents.path = "/search"
        appleMusicComponents.queryItems = [.init(name: "term", value: text)]
        // URLComponents leaves "+" as-is, but servers read "+" as a space. Encode it explicitly.
        appleMusicComponents.percentEncodedQuery = appleMusicComponents.percentEncodedQuery?
            .replacingOccurrences(of: "+", with: "%2B")
        return appleMusicComponents.url
    }

    init(text: String) {
        self.text = text
    }

    var body: some View {
        if settings.hideThemeSongsSearch {
            Button {
                isCopied = true
                UIPasteboard.general.string = text
                DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                    isCopied = false
                })
            } label: {
                Image(systemName: isCopied ? "checkmark" : "document.on.document")
                    .foregroundStyle(settings.getAccentColor())
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(.bordered)
            .contentTransition(.symbolEffect(.replace))
            .sensoryFeedback(.impact(weight: .light), trigger: isCopied)
        } else {
            Menu {
                Button {
                    UIPasteboard.general.string = text
                } label: {
                    Label("Copy", systemImage: "document.on.document")
                }

                if let spotifyURL, UIApplication.shared.canOpenURL(spotifyURL) {
                    Button {
                        openURL(spotifyURL)
                    } label: {
                        Label("Search in Spotify", systemImage: "magnifyingglass")
                    }
                }
                if let appleMusicURL {
                    Button {
                        openURL(appleMusicURL)
                    } label: {
                        Label("Search in Apple Music", systemImage: "magnifyingglass")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .padding(.vertical, 5)
            }
            .buttonStyle(.bordered)
        }
    }
}
