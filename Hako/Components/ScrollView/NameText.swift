//
//  NameText.swift
//  Hako
//
//  Created by Gao Tianrun on 7/6/24.
//

import SwiftUI

struct NameText: View {
    private let english: String?
    private let japanese: String?
    private let birthday: String?

    init(english: String?, japanese: String? = nil, birthday: String? = nil) {
        self.english = english
        self.japanese = japanese
        self.birthday = birthday
    }

    var body: some View {
        VStack {
            if let english {
                Text(english)
                    .bold()
                    .font(UIDevice.current.userInterfaceIdiom == .phone ? .title2 : .title)
                    .multilineTextAlignment(.center)
                    .contentShape(Rectangle())
            }
            Group {
                if let japanese {
                    Text(japanese)
                }
                if let birthday {
                    Text("Birthday: \(birthday)")
                }
            }
            .foregroundStyle(.secondary)
            .font(UIDevice.current.userInterfaceIdiom == .phone ? .body : .title3)
            .multilineTextAlignment(.center)
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .center)
        .clipShape(.rect(cornerRadius: 10))
        .contentShape(.rect(cornerRadius: 10))
        .contentShape(.contextMenuPreview, .rect(cornerRadius: 10))
        .contextMenu {
            if let english, !english.isEmpty {
                Button {
                    UIPasteboard.general.string = english
                } label: {
                    Text("Copy english name")
                    Text(english)
                }
            }
            if let japanese, !japanese.isEmpty {
                Button {
                    UIPasteboard.general.string = japanese
                } label: {
                    Text("Copy native language name")
                    Text(japanese)
                }
            }
            if let birthday, !birthday.isEmpty {
                Button {
                    UIPasteboard.general.string = birthday
                } label: {
                    Text("Copy birthday")
                    Text(birthday)
                }
            }
        }
    }
}
