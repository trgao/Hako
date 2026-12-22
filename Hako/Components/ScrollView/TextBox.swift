//
//  TextBox.swift
//  Hako
//
//  Created by Gao Tianrun on 20/6/25.
//

import SwiftUI

struct TextBox: View {
    @Environment(\.screenSize) private var screenSize
    @ScaledMetric private var chevronSize = 30
    @State private var isExpanded = false
    @State private var canBeExpanded = false
    @State private var revealed: Set<Int> = []
    private let title: String?
    private let text: String?

    init(title: String? = nil, text: String?) {
        self.title = title
        self.text = text
    }

    private var collapsedLineLimit: Int {
        screenSize.width >= 600 ? 8 : 4
    }

    var body: some View {
        if let text, !text.isEmpty {
            ScrollViewSection(title: title) {
                let textWithSpoilers = TextWithSpoilers(text, revealed: $revealed)
                VStack {
                    textWithSpoilers
                        .multilineTextAlignment(.leading)
                        .lineLimit(isExpanded ? nil : collapsedLineLimit)
                        .background {
                            textWithSpoilers
                                .lineLimit(collapsedLineLimit)
                                .hidden()
                                .background {
                                    ViewThatFits(in: .vertical) {
                                        textWithSpoilers
                                            .hidden()
                                            .onAppear { canBeExpanded = false }
                                        Color.clear
                                            .onAppear { canBeExpanded = true }
                                    }
                                }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineSpacing(2)
                    if canBeExpanded {
                        Button {
                            isExpanded.toggle()
                        } label: {
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .frame(width: chevronSize, height: chevronSize)
                                .bold()
                                .foregroundStyle(Color(.systemGray2))
                                .frame(maxWidth: .infinity, alignment: .center)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .onChange(of: text) {
                    isExpanded = false
                    revealed = []
                }
                .onChange(of: canBeExpanded) {
                    if !canBeExpanded {
                        isExpanded = false
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 15)
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
                .textActions(text)
            }
        }
    }
}

struct TextWithSpoilers: View {
    @Environment(\.openURL) private var openURL
    @Binding private var revealed: Set<Int>
    private let text: String

    init(_ text: String, revealed: Binding<Set<Int>>) {
        self.text = text
        self._revealed = revealed
    }

    private var markdown: String {
        var id = 0
        return text.replacing(/\[Spoiler[^\]]*\]([\s\S]*?)\[\/Spoiler\]/) { match -> String in
            defer { id += 1 }
            let toggle = "[[Spoiler]](hako://spoiler/\(id))"
            return revealed.contains(id) ? toggle + match.1 : toggle
        }
    }

    var body: some View {
        Text(.init(markdown))
            .environment(\.openURL, OpenURLAction { url in
                if url.scheme == "hako", url.host() == "spoiler", let id = Int(url.lastPathComponent) {
                    revealed.formSymmetricDifference([id])
                } else {
                    openURL(url)
                }
                return .handled
            })
    }
}
