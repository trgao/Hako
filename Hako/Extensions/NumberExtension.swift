//
//  NumberExtension.swift
//  Hako
//
//  Created by Gao Tianrun on 22/12/26.
//

import Foundation

extension Int? {
    func formatCount() -> String {
        guard let count = self, count != 0 else {
            return "?"
        }
        return String(count)
    }

    func formatCount(_ unit: String) -> String {
        "\(formatCount()) \(unit)\(self == 1 ? "" : "s")"
    }
}

extension Int {
    func formatCount() -> String {
        Optional(self).formatCount()
    }

    func formatCount(_ unit: String) -> String {
        Optional(self).formatCount(unit)
    }
}

extension Double? {
    func formatScore() -> String {
        "\(self.map { String($0) } ?? "N/A") ⭐"
    }
}
