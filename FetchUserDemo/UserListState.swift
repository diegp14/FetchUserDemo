//
//  UserListState.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/04/26.
//

import Foundation

enum UserListState: Equatable {
    case idle
    case loading
    case loaded(LoadedUser)
    case empty(reason: EmptyReason)
    case error(String)
    
    struct LoadedUser: Equatable {
        let allUsers: [User]
        let filteredUsers: [User]
        let searchQuery: String
        
        var isFiltered: Bool { !searchQuery.isEmpty }
        
        var displayedUsers: [User] { isFiltered ? filteredUsers : allUsers }
    }
    
    enum EmptyReason: Equatable {
        case noUsers
        case noSearchResults(query: String)
    }
}
