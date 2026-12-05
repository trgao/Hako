//
//  SimplePaginatedController.swift
//  Hako
//
//  Created by Gao Tianrun on 5/12/26.
//

import Foundation

@MainActor
final class SimplePaginatedController<Item: Identifiable>: ObservableObject {
    @Published private(set) var items: [Item] = []
    @Published private(set) var loadingState: LoadingEnum = .loading
    private var page = 1
    private var canLoadMore = true
    private let fetch: (Int) async throws -> [Item]

    init(fetch: @escaping (Int) async throws -> [Item]) {
        self.fetch = fetch
    }

    func refresh() async {
        loadingState = .loading
        page = 1
        canLoadMore = true

        do {
            let result = try await fetch(1)
            page = 2
            canLoadMore = !result.isEmpty
            items = result
            loadingState = .idle
        } catch {
            loadingState = .error
        }
    }

    func loadMore() async {
        guard loadingState == .idle, canLoadMore, !items.isEmpty else {
            return
        }

        loadingState = .paginating
        if let result = try? await fetch(page) {
            page += 1
            canLoadMore = !result.isEmpty
            items.append(contentsOf: result)
        }
        loadingState = .idle
    }

    func loadMoreIfNeeded(current item: Item) async {
        if items.suffix(5).contains(where: { $0.id == item.id }) {
            await loadMore()
        }
    }
}
