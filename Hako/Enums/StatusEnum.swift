//
//  StatusEnum.swift
//  Hako
//
//  Created by Gao Tianrun on 15/5/24.
//

import SwiftUI

enum StatusEnum: String, Codable {
    case watching, completed, onHold, dropped, planToWatch, reading, planToRead, none

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let status = try? container.decode(String.self)
        switch status {
        case "watching": self = .watching
        case "completed": self = .completed
        case "on_hold": self = .onHold
        case "dropped": self = .dropped
        case "plan_to_watch": self = .planToWatch
        case "reading": self = .reading
        case "plan_to_read": self = .planToRead
        default: self = .none
        }
    }

    func toParameter() -> String {
        switch self {
        case .watching: "watching"
        case .completed: "completed"
        case .onHold: "on_hold"
        case .dropped: "dropped"
        case .planToWatch: "plan_to_watch"
        case .reading: "reading"
        case .planToRead: "plan_to_read"
        default: ""
        }
    }

    func toString() -> String {
        switch self {
        case .none: "All"
        case .watching: "Watching"
        case .completed: "Completed"
        case .onHold: "On hold"
        case .dropped: "Dropped"
        case .planToWatch: "Plan to watch"
        case .reading: "Reading"
        case .planToRead: "Plan to read"
        }
    }

    func toColour() -> Color {
        switch self {
        case .watching, .reading: .green
        case .completed: .blue
        case .onHold: .yellow
        case .dropped: .red
        default: .primary
        }
    }

    func toIcon() -> String {
        switch self {
        case .none: "circle.circle"
        case .watching: "play.circle"
        case .completed: "checkmark.circle"
        case .onHold: "pause.circle"
        case .dropped: "minus.circle"
        case .planToWatch, .planToRead: "plus.circle.dashed"
        case .reading: "book.circle"
        }
    }
}
