//
//  CompaniesListView.swift
//  Hako
//
//  Created by Gao Tianrun on 9/1/26.
//

import SwiftUI

struct CompaniesListView: View {
    @StateObject private var controller = SimplePaginatedController { page in
        try await NetworkManager.shared.getCompanies(page: page)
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
                        ForEach(controller.items) { company in
                            if let title = company.titles?.first(where: { $0.type == "Default" })?.title {
                                NavigationLink(value: Route.groupDetail(GroupDetail(id: company.id, name: title, type: .anime, group: "producers"))) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(title).bold()
                                        Group {
                                            if let established = company.established {
                                                Text("Established on \(established.toString())")
                                            }
                                            if let favorites = company.favorites {
                                                Text("\(favorites) favourites")
                                            }
                                            if let count = company.count {
                                                Text("\(count) anime")
                                            }
                                        }
                                        .foregroundStyle(.secondary)
                                        .font(.footnote)
                                    }
                                }
                                .onAppear {
                                    Task {
                                        await controller.loadMoreIfNeeded(current: company)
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
        .navigationTitle("Companies")
    }
}
