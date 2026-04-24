//
//  ViewState.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation

enum ViewState {
    case idle
    case loading
    case loaded
    case error(String)
    case empty
    case noInternet
}
