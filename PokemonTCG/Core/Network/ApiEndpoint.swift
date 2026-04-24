//
//  ApiEndpoint.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation
import Alamofire

enum ApiEndpoint {
    case getCards(page: Int, pageSize: Int, query: String?)
    case getTypes
    case getCardDetail(id: String)
    
    var baseURL: String {
        return "https://api.pokemontcg.io/v2"
    }
    
    var headers: HTTPHeaders {
        switch self {
        default:
            return [
                "X-Api-Key": "6bae5339-fa77-4600-b23c-16f80e051b38"
            ]
        }
    }
    
    var path: String {
        switch self {
        case .getCards:
            return "/cards"
        case .getTypes:
            return "/types"
        case .getCardDetail(let id):
            return "/cards/\(id)"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        default:
            return .get
        }
    }
    
    var queryParameters: Parameters? {
        switch self {
        case let .getCards(page, pageSize, query):
            var params: Parameters = [
                "page": page,
                "pageSize": pageSize
            ]
            
            if let query = query {
                params["q"] = query
            }
            
            return params
            
        default:
            return nil
        }
    }
}
