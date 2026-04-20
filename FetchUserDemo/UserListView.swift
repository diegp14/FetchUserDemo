//
//  UserListView.swift
//  FetchUserDemo
//
//  Created by Diego Guzman on 19/04/26.
//

import Foundation
import SwiftUI

struct UserListView: View {
    @State private var viewModel = UserListViewModel()
    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle:
                    Color.clear
                case .loading:
                    LoadingView()
                case .loaded(let data):
                    UserListContent(data: data)
                case .empty(let reason):
                    EmptyStateView(reason: reason)
                case .error(let message):
                    ErrorView(message: message){
                        viewModel.send(.retryAfterError)
                    }
                }
            }
            .navigationTitle("Usuarios")
            .searchable(
                text: searchQuery,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Buscar por nombre o email"
            
            )
            .onAppear{
                if case .idle = self.viewModel.state {
                    viewModel.send(.loadUsers)
                }
            }
            .refreshable {
                viewModel.send(.loadUsers)
            }
        }
    }
    
    private var searchQuery: Binding<String> {
        Binding {
            if case .loaded(let data) = viewModel.state {
                return data.searchQuery
            }
            return ""
        } set: { newValue in
            viewModel.send(.searchChanged(newValue))
        }

    }
}

private struct UserListContent: View {
    let data: UserListState.LoadedUser
    var body: some View {
        List {
            if data.isFiltered {
                Section {
                    Text("\(data.filteredUsers.count) resultado(s) para '\(data.searchQuery)'")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Section {
                ForEach(data.displayedUsers) { user in
                    UserRow(user: user)
                }
            }
        }
        .listStyle(.insetGrouped)
        .animation(.default, value: data.displayedUsers)
    }
}

private struct UserRow: View {
    let user: User
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(user.name)
                .font(.body)
                .fontWeight(.medium)
            Text(user.email)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text(user.phone)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Cargando usuarios...")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

private struct EmptyStateView: View {
    let reason: UserListState.EmptyReason
    
    var body: some View {
        ContentUnavailableView {
            switch reason {
            case .noUsers:
                Label("Sin usuarios", systemImage: "person.slash")
            case .noSearchResults(let query):
                Label("Sin resultados", systemImage: "magnifyingglass")
                    .symbolEffect(.bounce, value: query)
            }
        } description: {
            switch reason {
                case .noUsers:
                Text("No hay usuarios registrados en el sistema")
            case .noSearchResults(let query):
                Text("No se encontraron usuarios para \"\(query)\".")
            }
        }
    }
}


private struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    var body: some View {
        ContentUnavailableView {
            Label("Error de conexión", systemImage: "wifi.slash")
        } description: {
            Text(message)
        } actions: {
            Button {
                onRetry()
            } label: {
                Text("Reintentar")
            }
        }
    }
}

#Preview {
    UserListView()
}

#Preview("Error View") {
    ErrorView(message: "Error de conexión", onRetry: {})
}

#Preview("Empty View: No Users", body: { EmptyStateView(reason: .noUsers) })

#Preview("Empty View: Search") {
    EmptyStateView(reason: .noSearchResults( query: "Bar"))
}

