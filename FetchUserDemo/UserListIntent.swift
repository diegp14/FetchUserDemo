//
//  UserListIntent.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/04/26.
//

import Foundation

enum UserListIntent {
    case loadUsers
    case searchChanged(String)
    case clearSearch
    case retryAfterError
    
}
