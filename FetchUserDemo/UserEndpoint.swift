//
//  UserEndpoint.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/01/26.
//

import Foundation

enum UserEndpoint: EndpointProtocol {
    case users
    case user(id: Int)
    
    var url: URL {
        switch self {
        case .users:
                return URL(string: "https://jsonplaceholder.typicode.com/users")!
        case .user(id: let id):
                return URL(string: "https://jsonplaceholder.typicode.com/users/\(id)")!
        }
    }
    var method: HTTPMethod {
        .get
    }
    var headers: [String : String] {
        ["Content-Type": "application/json"]
    }
    var body: Data? {
        nil
    }
    
    
}
