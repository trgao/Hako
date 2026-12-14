//
//  InterestStackDetailsView.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import SwiftUI

struct InterestStackDetailsView: View {
    @StateObject private var controller: InterestStackDetailController
    @State private var isRefresh = false
    private let id: Int

    init(id: Int) {
        self.id = id
        self._controller = StateObject(wrappedValue: InterestStackDetailController(id: id))
    }

    init(stack: InterestStack) {
        self.id = stack.id
        self._controller = StateObject(wrappedValue: InterestStackDetailController(stack: stack))
    }

    var body: some View {
        ZStack {
            if let stack = controller.stack {
                ScrollView {
                    VStack {
                        VStack(alignment: .leading) {
                            Text(stack.title).font(.title.bold())
                            if let username = stack.authorUsername {
                                HStack(spacing: 0) {
                                    Text("by ").foregroundStyle(.secondary)
                                    NavigationLink(username, value: Route.userList(UserList(username: username)))
                                }
                                .font(.footnote)
                            }
                            Text("\(stack.entryCount.formatted()) entries ・ \(stack.restackCount.formatted()) restacks")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 17)
                        TextBox(text: stack.description)
                        if controller.loadingState == .loading && stack.isEmpty() {
                            ProgressView()
                        } else if !stack.isEmpty() {
                            VStack(spacing: 5) {
                                ForEach(stack.entries ?? []) { item in
                                    InterestStackEntryItem(type: stack.stackType, entry: item)
                                }
                            }
                            .padding(.horizontal, 17)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .refreshable {
                    isRefresh = true
                }
                .task(id: isRefresh) {
                    if controller.loadingState == .error || isRefresh {
                        await controller.refresh()
                        isRefresh = false
                    }
                }
                .background(ImageFrame(id: "", imageUrl: nil, imageSize: .background))
            } else if controller.loadingState == .error {
                ErrorView(refresh: { await controller.refresh() })
            }
            if controller.loadingState == .loading && controller.stack == nil {
                LoadingView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(controller.stack?.title ?? "")
        .toolbar(removing: .title)
        .toolbar {
            if controller.loadingState == .error {
                Button {
                    Task {
                        await controller.refresh()
                    }
                } label: {
                    Image(systemName: "exclamationmark.triangle")
                }
            }
            ShareLink(item: URL(string: "https://myanimelist.net/stacks/\(id)")!) {
                Image(systemName: "square.and.arrow.up")
            }
        }
    }
}
