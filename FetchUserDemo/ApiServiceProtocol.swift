//
//  ApiServiceProtocol.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 18/01/26.
//

import Foundation
import Combine


protocol ApiServiceProtocol {
    func request<T: Decodable>(_ endpoint: EndpointProtocol) -> AnyPublisher<T, Error>
}
