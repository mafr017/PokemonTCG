//
//  ApiError.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation

enum ApiError: Error {
    case noInternet
    case timeout
    case serverError(Int)
    case decodingError
    case unknown(Error)
}
