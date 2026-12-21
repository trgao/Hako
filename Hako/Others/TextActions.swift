//
//  TextActions.swift
//  Hako
//
//  Created by Gao Tianrun on 21/12/26.
//

import SwiftUI
import Translation

struct TextActions: ViewModifier {
    @State private var showTranslation = false
    let text: String

    func body(content: Content) -> some View {
        if #available(iOS 27, *) {
            content
                .textSelection(.enabled)
        } else {
            content
                .contentShape(.contextMenuPreview, .rect(cornerRadius: 10))
                .contextMenu {
                    Button {
                        UIPasteboard.general.string = text
                    } label: {
                        Label("Copy", systemImage: "document.on.document")
                    }
                    if !ProcessInfo.processInfo.isMacCatalystApp {
                        Button {
                            showTranslation = true
                        } label: {
                            Label("Translate", systemImage: "translate")
                        }
                    }
                }
                .translationPresentation(isPresented: $showTranslation, text: text)
        }
    }
}

extension View {
    func textActions(_ text: String) -> some View {
        modifier(TextActions(text: text))
    }
}
