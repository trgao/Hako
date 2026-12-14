//
//  CustomiseExploreView.swift
//  Hako
//
//  Created by Gao Tianrun on 17/10/26.
//

import SwiftUI

struct CustomiseExploreView: View {
    @EnvironmentObject private var settings: SettingsManager
    @State private var editMode: EditMode = .inactive

    private var availableItems: [String] {
        Constants.exploreItems.filter { !settings.exploreItems.contains($0) }
    }

    var body: some View {
        List {
            Section("Displayed items") {
                ForEach(settings.exploreItems, id: \.self) { item in
                    if !settings.replaceTopWithSchedule && item == "top" {
                        EmptyView()
                    } else {
                        Label(item.capitalized, systemImage: Constants.exploreItemIcons[item] ?? "")
                    }
                }
                .onMove { source, destination in
                    settings.exploreItems.move(
                        fromOffsets: source,
                        toOffset: destination
                    )
                }
                .onDelete { offsets in
                    withAnimation {
                        settings.exploreItems.remove(atOffsets: offsets)
                    }
                }
            }

            Section("Available items") {
                ForEach(availableItems, id: \.self) { item in
                    if !settings.replaceTopWithSchedule && item == "top" {
                        EmptyView()
                    } else {
                        HStack {
                            Label(item.capitalized, systemImage: Constants.exploreItemIcons[item] ?? "")
                            Spacer()
                            Button {
                                withAnimation {
                                    settings.exploreItems.append(item)
                                }
                            } label: {
                                Image(systemName: "plus").foregroundStyle(.tint)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .navigationTitle("Customise explore items")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.editMode, $editMode)
        .toolbar {
            Button {
                withAnimation {
                    editMode = editMode == .active ? .inactive : .active
                }
            } label: {
                Image(systemName: editMode == .active ? "checkmark" : "square.and.pencil")
            }
        }
    }
}
