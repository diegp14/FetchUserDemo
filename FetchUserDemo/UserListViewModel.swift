//
//  UserListViewModel.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/04/26.
//

import Foundation
import Combine


@Observable
final class UserListViewModel {
    
    private(set) var state: UserListState = .idle
    
    private let apiService: ApiServiceProtocol
    
    private var cancellables: Set<AnyCancellable> = []
    
    private var searchSubject: PassthroughSubject<String, Never> = .init()
    
    init(apiService: ApiServiceProtocol = ApiService()){
        self.apiService = apiService
        setupSearchPipeline()
    }
    
    func send(_ intent: UserListIntent) {
        switch intent {
        case .loadUsers:
            fetchUsers()
        case .searchChanged(let text):
            self.searchSubject.send(text)
        case .clearSearch:
            self.searchSubject.send("")
        case .retryAfterError:
            fetchUsers()
        }
    }
    
    
    private func setupSearchPipeline() {
        searchSubject
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] query in
                self?.applySearch(query: query)
            }
            .store(in: &cancellables)
    }
    
    private func fetchUsers() {
        state = .loading
        apiService.request(UserEndpoint.users)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.state = .error(error.localizedDescription)
                }
            } receiveValue: { [weak self] (users: [User]) in
                guard let self else { return }
                if users.isEmpty {
                    self.state = .empty(reason: .noUsers)
                }else {
                    self.state = .loaded(
                        .init(allUsers: users, filteredUsers: users, searchQuery: "")
                    )
                }
            }
            .store(in: &cancellables)
    }
    
    private func applySearch(query: String) {
        guard case .loaded(let loadedUser) = state else {
            return
        }
        if query.isEmpty {
            state = .loaded(.init(allUsers: loadedUser.allUsers, filteredUsers: loadedUser.allUsers, searchQuery: ""))
            return
        }
        let filtered = loadedUser.allUsers.filter{
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.email.localizedCaseInsensitiveContains(query)
        }
        if filtered.isEmpty {
            state = .empty(reason: .noSearchResults(query: query))
        }else {
            state = .loaded(.init(allUsers: loadedUser.allUsers, filteredUsers: filtered, searchQuery: query))
        }
    }
}
