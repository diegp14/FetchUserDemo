//
//  UserService.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 18/01/26.
//

import Foundation
import Combine

class ApiService: ApiServiceProtocol {
    
    // Implementa la función del protocolo
    func request<T>(_ endpoint: any EndpointProtocol) -> AnyPublisher<T, any Error> where T : Decodable {
        var request = URLRequest(url: endpoint.url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        request.httpBody = endpoint.body
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { output in
                guard let response = output.response as? HTTPURLResponse,
                      200..<300 ~= response.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return output.data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    

}
