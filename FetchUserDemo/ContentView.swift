//
//  ContentView.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 18/01/26.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = UserViewModel()
    
    var body: some View {
     NavigationStack {
            Group {
             if viewModel.isLoading {
                 ProgressView("Cargando...")
             } else if let error = viewModel.error {
                 Text(error)
                     .foregroundStyle(.red)
             }else {
                 List(viewModel.users) { user in
                     VStack(alignment: .leading, spacing: 8) {
                         Text(user.name)
                             .font(.headline)
                         Text(user.email)
                     }
                 }
             }
         }
            .navigationTitle("Users")
            .onAppear{
                viewModel.getUsers()
            }
        }
    }
}

#Preview {
    ContentView()
}
