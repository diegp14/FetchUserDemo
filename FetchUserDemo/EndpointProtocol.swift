//
//  EndpointProtocol.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/01/26.
//

import Foundation

protocol EndpointProtocol {
    var url: URL { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var body: Data? { get }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}
