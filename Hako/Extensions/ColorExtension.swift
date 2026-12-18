//
//  ColorExtension.swift
//  Hako
//
//  Created by Gao Tianrun on 18/12/26.
//

import SwiftUI

extension Color {
    var contrastingTextColor: Color {
        switch self {
        case .primary: Color(.systemBackground)
        case .green, .teal, .orange, .yellow, .mint, .cyan: .black
        default: .white
        }
    }
}
