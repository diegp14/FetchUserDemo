//
//  UserViewModel.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/01/26.
//

import Foundation
import Combine

final class UserViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var isLoading: Bool = false
    @Published var error: String?
    
    private var apiService: ApiServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(apiService: ApiServiceProtocol = ApiService()){
        self.apiService = apiService
    }
    
    func getUsers(){
        isLoading = true
        apiService.request(UserEndpoint.users)
            .receive(on: DispatchQueue.main) // Se mueve al hilo principal
            .sink { [weak self] completion in // para evitar retain cycle
                self?.isLoading = false
                if case let .failure(error) = completion {
                                    self?.error = error.localizedDescription
                                }
            } receiveValue: { [weak self]  (users: [User]) in
                self?.users = users
            }
            .store(in: &cancellables)
    }
}
