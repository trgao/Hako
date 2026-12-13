//
//  MagazinesListView.swift
//  Hako
//
//  Created by Gao Tianrun on 9/1/26.
//

import SwiftUI

struct MagazinesListView: View {
    @StateObject private var controller = SimplePaginatedController { page in
        try await NetworkManager.shared.getMagazines(page: page)
    }
    @State private var isRefresh = false

    var body: some View {
        ZStack {
            if controller.loadingState == .error && controller.items.isEmpty {
                ErrorView(refresh: controller.refresh)
            } else {
                List {
                    if controller.loadingState == .loading && controller.items.isEmpty {
                        LoadingList(showImage: false)
                    } else {
                        ForEach(controller.items) { magazine in
                            if let name = magazine.name {
                                NavigationLink(value: Route.groupDetail(GroupDetail(id: magazine.id, name: name, type: .manga, group: "magazines"))) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(name).bold()
                                        if let count = magazine.count {
                                            Text("\(count) manga")
                                                .foregroundStyle(.secondary)
                                                .font(.footnote)
                                        }
                                    }
                                }
                                .onAppear {
                                    Task {
                                        await controller.loadMoreIfNeeded(current: magazine)
                                    }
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
        .navigationTitle("Magazines")
    }
}
