//
//  InterestStackDetailController.swift
//  Hako
//
//  Created by Gao Tianrun on 11/12/26.
//

import Foundation

@MainActor
class InterestStackDetailController: ObservableObject {
    @Published var stack: InterestStack?
    @Published var loadingState: LoadingEnum = .loading
    private let id: Int
    private let networker = NetworkManager.shared

    init(id: Int) {
        self.id = id
        Task {
            await refresh()
        }
    }

    init(stack: InterestStack) {
        self.id = stack.id
        self.stack = stack
        Task {
            await refresh()
        }
    }

    func refresh() async {
        loadingState = .loading
        do {
            stack = try await networker.getInterestStack(id: id)
            loadingState = .idle
        } catch {
            loadingState = .error
        }
    }
}
