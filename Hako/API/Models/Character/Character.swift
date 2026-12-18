//
//  Character.swift
//  Hako
//
//  Created by Gao Tianrun on 2/5/24.
//

import Foundation

struct Character: Codable, Identifiable, Hashable {
    var id: Int { malId }
    let malId: Int
    let name: String?
    let nameKanji: String?
    let about: String?
    let images: Images?
    let favorites: Int?
    let anime: [Animeography]?
    let manga: [Mangaography]?
    let voices: [Voice]?
    var isPartial: Bool?

    init(id: Int, name: String?, imageUrl: String?) {
        self.malId = id
        self.name = name
        self.nameKanji = nil
        self.about = nil
        self.images = Images(imageUrl: imageUrl)
        self.favorites = nil
        self.anime = nil
        self.manga = nil
        self.voices = nil
        self.isPartial = true
    }

    // Used to check if the model has been loaded from API or just used information from previous page
    func isEmpty() -> Bool {
        return isPartial == true
    }
}
