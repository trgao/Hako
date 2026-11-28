//
//  Upcoming.swift
//  Hako
//
//  Created by Gao Tianrun on 26/3/26.
//

import SwiftUI

struct Upcoming: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var settings: SettingsManager
    private let nextEpisode: NextAiringEpisode?
    private let load: () async -> Void

    init(nextEpisode: NextAiringEpisode?, load: @escaping () async -> Void) {
        self.nextEpisode = nextEpisode
        self.load = load
    }

    var body: some View {
        VStack {
            if let nextEpisode {
                TimelineView(.everyMinute) { context in
                    let airingDate = Date(timeIntervalSince1970: TimeInterval(nextEpisode.airingAt))
                    var countdown: String {
                        guard airingDate > context.date else {
                            return "aired"
                        }

                        let formatter = DateComponentsFormatter()
                        formatter.allowedUnits = [.day, .hour, .minute]
                        formatter.maximumUnitCount = 2
                        formatter.unitsStyle = .full
                        formatter.zeroFormattingBehavior = .dropAll

                        guard let text = formatter.string(from: context.date, to: airingDate) else {
                            return "airing soon"
                        }

                        return "airing in " + text
                    }
                    let upcomingText = "Episode \(nextEpisode.episode) \(countdown) (\(airingDate.toFullString()))"
                    ScrollViewSection {
                        Label(upcomingText, systemImage: "alarm.fill")
                            .foregroundStyle(settings.getAccentColor())
                            .font(.footnote.bold())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(colorScheme == .light ? Color(.systemBackground) : Color(.systemGray6))
                            .contentShape(RoundedRectangle(cornerRadius: 10))
                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 10))
                            .contextMenu {
                                Button {
                                    UIPasteboard.general.string = upcomingText
                                } label: {
                                    Text("Copy")
                                    Text(upcomingText)
                                }
                            }
                    }
                }
            }
        }
        .task {
            await load()
        }
    }
}
