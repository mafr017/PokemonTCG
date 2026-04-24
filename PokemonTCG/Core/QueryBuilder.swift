//
//  QueryBuilder.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation

struct QueryBuilder {
    
    static func build(types: String?, name: String?, evolvesFrom: String?) -> String? {
        var components: [String] = []
        
        if let types = types, !types.isEmpty {
            components.append("types:*\(types)*")
        }
        
        if let name = name, !name.isEmpty {
            components.append("name:*\(name)*")
        }
        
        if let evolvesFrom = evolvesFrom, !evolvesFrom.isEmpty {
            components.append("evolvesFrom:*\(evolvesFrom)*")
        }
        
        return components.isEmpty ? nil : components.joined(separator: " AND ")
    }
}
