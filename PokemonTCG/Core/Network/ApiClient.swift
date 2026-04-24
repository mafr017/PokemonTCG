//
//  ApiClient.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import Foundation
import Alamofire

protocol ApiClientProtocol {
    func request<T: Decodable>(
        endpoint: ApiEndpoint,
        completion: @escaping (Result<T, ApiError>) -> Void
    )
}

final class ApiClient: ApiClientProtocol {
    static let shared = ApiClient()
    
    private init() {}
    
    func request<T: Decodable>(
        endpoint: ApiEndpoint,
        completion: @escaping (Result<T, ApiError>) -> Void
    ) {
        
        let url = endpoint.baseURL + endpoint.path
        
        AF.request(
            url,
            method: endpoint.method,
            parameters: endpoint.queryParameters,
            encoding: URLEncoding.queryString,
            headers: endpoint.headers
        )
        .validate()
        .responseDecodable(of: T.self) { response in
            
            switch response.result {
                
            case .success(let data):
                completion(.success(data))
                
            case .failure(let error):
                let mappedError = self.mapError(response: response, error: error)
                completion(.failure(mappedError))
            }
        }
    }
}

private extension ApiClient {
    
    func mapError<T>(
        response: AFDataResponse<T>,
        error: AFError
    ) -> ApiError {
        
        if let urlError = error.underlyingError as? URLError {
            switch urlError.code {
            case .notConnectedToInternet:
                return .noInternet
            case .timedOut:
                return .timeout
            default:
                return .unknown(error)
            }
        }
        
        if let statusCode = response.response?.statusCode {
            return .serverError(statusCode)
        }
        
        if error.isResponseSerializationError {
            return .decodingError
        }
        
        return .unknown(error)
    }
}
