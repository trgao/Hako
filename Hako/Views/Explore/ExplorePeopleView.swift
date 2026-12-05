//
//  ExplorePeopleView.swift
//  Hako
//
//  Created by Gao Tianrun on 7/1/26.
//

import SwiftUI

struct ExplorePeopleView: View {
    @StateObject private var controller = SimplePaginatedController { page in
        try await NetworkManager.shared.getPeople(page: page)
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
                        ForEach(controller.items) { person in
                            PersonListItem(person: person)
                                .onAppear {
                                    Task {
                                        await controller.loadMoreIfNeeded(current: person)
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
        .navigationTitle("People")
    }
}
