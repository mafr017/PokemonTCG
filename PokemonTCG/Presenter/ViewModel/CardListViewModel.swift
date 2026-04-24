//
//  CardListViewModel.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation

final class CardListViewModel {
    
    private let apiClient: ApiClientProtocol
    
    var cards: [PokemonCard] = []
    var types: [String] = []
    
    var onDataChanged: (() -> Void)?
    var onStateChange: ((ViewState) -> Void)?
    var onLoadMoreCompleted: (() -> Void)?
    var onFiltersLoaded: (() -> Void)?
    
    private(set) var state: ViewState = .idle {
        didSet { onStateChange?(state) }
    }
    
    // pagination
    private var currentPage = 1
    private let pageSize = 8
    private var isLoading = false
    private var canLoadMore = true
    
    // filter
    private var selectedType: String?
    private var searchText: String?
    private var evolvesFrom: String?
    
    init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
    }
    
    func initialLoad() {
        Task {
            isLoading = true
            state = .loading
            async let fetchCardsTask: () = loadFirstListCards()
            async let filterTask: () = loadFilters()
            await fetchCardsTask
            await filterTask
        }
    }
    
    func loadFirstListCards() async {
        currentPage = 1
        canLoadMore = true
        cards = []
        await fetchCards(isLoadMore: false)
    }
    
    private func loadFilters() async {
        await fetchTypes()
        onFiltersLoaded?()
    }
    
    private func fetchCards(isLoadMore: Bool) async {
        
        isLoading = true
        state = .loading
        
        let query = QueryBuilder.build(
            types: selectedType,
            name: searchText,
            evolvesFrom: evolvesFrom
        )
        
        apiClient.request(
            endpoint: .getCards(
                page: currentPage,
                pageSize: pageSize,
                query: query
            )
        ) { [weak self] (result: Result<PokemonCardsResponse, ApiError>) in
            
            guard let self = self else { return }
            self.isLoading = false
            
            switch result {
            case .success(let response):
                    
                if response.count == 0 {
                    canLoadMore = false
                    
                    if !isLoadMore && cards.isEmpty {
                        onStateChange?(.empty)
                    } else {
                        onStateChange?(.loaded)
                    }
                    
                    return
                }
                
                guard let data = response.data else {
                    onStateChange?(.empty)
                    return
                }
                
                if isLoadMore {
                    cards.append(contentsOf: data)
                    onLoadMoreCompleted?()
                } else {
                    cards = data
                    onStateChange?(cards.isEmpty ? .empty : .loaded)
                }
                
                canLoadMore = response.count >= pageSize
                
            case .failure(let error):
                self.state = .error(self.mapError(error))
            }
        }
    }
    
    
    func loadMore() {
        guard !isLoading, canLoadMore else { return }
        Task {
            isLoading = true
            currentPage += 1
            await fetchCards(isLoadMore: true)
            if types.count == 0 {
                await fetchTypes()
            }
            isLoading = false
        }
    }
    
    func applySearch(_ name: String?, isByName: Bool) {
        if isByName {
            searchText = name?.isEmpty == true ? nil : name
            evolvesFrom = nil
        } else {
            evolvesFrom = name?.isEmpty == true ? nil : name
            searchText = nil
        }
        
        Task { await loadFirstListCards() }
    }
    
    func applyFilter(type: String?) {
        selectedType = type
        Task { await loadFirstListCards() }
    }
    
    func fetchTypes() async {
            state = .loading
            
            apiClient.request(
                endpoint: .getTypes
            ) { [weak self] (result: Result<PokemonTypesResponse, ApiError>) in
                
                guard let self = self else { return }
                
                switch result {
                case .success(let response):
                    print((response.data?.sorted())!)
                    self.types = (response.data?.sorted())!
                    self.state = .loaded
                    self.onFiltersLoaded?()
                    
                case .failure(let error):
                    self.state = .error(self.mapError(error))
                }
            }
        }
}

private extension CardListViewModel {
    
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
