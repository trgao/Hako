//
//  APIDataResponse.swift
//  Hako
//
//  Created by Gao Tianrun on 28/4/24.
//

import Foundation

struct APIDataResponse<Data: Codable>: Codable {
    let data: Data
}
