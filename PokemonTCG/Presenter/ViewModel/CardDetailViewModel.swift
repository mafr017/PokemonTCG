//
//  CardDetailViewModel.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation

final class CardDetailViewModel {
    
    private let apiClient: ApiClientProtocol
    
    var card: PokemonCard?
    var cardId: String
    
    var onDataChanged: (() -> Void)?
    var onStateChange: ((ViewState) -> Void)?
    
    private(set) var state: ViewState = .idle {
        didSet { onStateChange?(state) }
    }
    
    init(pokemonId: String, apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
        self.cardId = pokemonId
    }
    
    func fetchDetail() {
        state = .loading
        
        apiClient.request(
            endpoint: .getCardDetail(id: cardId)
        ) { [weak self] (result: Result<PokemonCardDettailResponse, ApiError>) in
            
            guard let self = self else { return }
            
            switch result {
            case .success(let response):
                self.card = response.data
                self.state = .loaded
                self.onDataChanged?()
                
            case .failure(let error):
                self.state = .error(self.mapError(error))
            }
        }
    }
}

private extension CardDetailViewModel {
    
    func mapError(_ error: ApiError) -> String {
        switch error {
        case .noInternet:
            return "No internet connection"
        case .timeout:
            return "Request timeout"
        case .serverError(let code):
            return "Server error (\(code))"
        case .decodingError:
            return "Data error"
        case .unknown:
            return "Something went wrong"
        }
    }
}
