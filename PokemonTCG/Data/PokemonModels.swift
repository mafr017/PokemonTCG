//
//  PokemonModels.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation
struct PokemonCardsResponse: Decodable {
    let data: [PokemonCard]?
    let page, pageSize, count, totalCount: Int
}

struct PokemonCardDettailResponse: Decodable {
    let data: PokemonCard?
}

struct PokemonCard: Decodable {
    let id: String
    let name: String
    let rarity: String?
    let hp: String?
    let evolvesFrom: String?
    let evolvesTo: [String]?
    let types: [String]
    let images: PokemonImage
}

struct PokemonImage: Decodable {
    let small: String
    let large: String
}

struct PokemonTypes: Decodable {
    let types: [String]
}

struct PokemonTypesResponse: Decodable {
    let data: [String]?
}
