//
//  DepedencyInjection.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 23/04/26.
//

import Foundation

final class DepedencyInjectionContainer {
    
    static let shared = DepedencyInjectionContainer()
    
    private init() {}
    
    lazy var apiClient: ApiClientProtocol = ApiClient.shared
    lazy var networkMonitor: NetworkMonitorProtocol = NetworkMonitor()
    
    func pokemonListViewModel() -> CardListViewModel {
        CardListViewModel(apiClient: apiClient)
    }
    
    func pokemonDetailViewModel(id: String) -> CardDetailViewModel {
        CardDetailViewModel(pokemonId: id, apiClient: apiClient)
    }
}
