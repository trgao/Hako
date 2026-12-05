//
//  ExploreCharactersView.swift
//  Hako
//
//  Created by Gao Tianrun on 7/1/26.
//

import SwiftUI

struct ExploreCharactersView: View {
    @StateObject private var controller = SimplePaginatedController { page in
        try await NetworkManager.shared.getCharacters(page: page)
    }
    @State private var isRefresh = false

    var body: some View {
        ZStack {
            if controller.loadingState == .error && controller.items.isEmpty {
                ErrorView(refresh: controller.refresh)
            } else {
                List {
                    if controller.loadingState == .loading && controller.items.isEmpty {
                        LoadingList()
                    } else {
                        ForEach(controller.items) { character in
                            CharacterListItem(character: character)
                                .onAppear {
                                    Task {
                                        await controller.loadMoreIfNeeded(current: character)
                                    }
                                }
                        }
                        if controller.loadingState == .paginating {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                        }
                    }
                }
                .disabled(controller.loadingState == .loading && controller.items.isEmpty)
                .refreshable {
                    isRefresh = true
                }
                .task(id: isRefresh) {
                    if controller.items.isEmpty || isRefresh {
                        await controller.refresh()
                        isRefresh = false
                    }
                }
                if isRefresh {
                    LoadingView()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Characters")
    }
}
