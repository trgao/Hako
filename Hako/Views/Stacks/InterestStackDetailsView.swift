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

    var body: some View {
        ZStack {
            if let stack = controller.stack {
                ScrollView {
                    VStack(spacing: 10) {
                        VStack(alignment: .leading) {
                            Text(stack.title).font(.title.bold())
                            if let username = stack.authorUsername {
                                Text("by \(username)")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                            Text("\(stack.entryCount.formatted()) entries ・ \(stack.restackCount.formatted()) restacks")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            if let description = stack.description, !description.isEmpty {
                                Text(description)
                                    .font(.subheadline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 17)
                                    .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 10))
                            }
                        }
                        .padding(.vertical, 10)
                        ForEach(controller.stack?.entries ?? []) { item in
                            InterestStackEntryItem(type: stack.stackType, entry: item)
                        }
                    }
                    .padding(.horizontal, 17)
                    .padding(.vertical, 20)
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
        .toolbar {
            ShareLink(item: URL(string: "https://myanimelist.net/stacks/\(id)")!) {
                Image(systemName: "square.and.arrow.up")
            }
        }
    }
}
