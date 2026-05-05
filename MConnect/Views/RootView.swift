//
//  RootView.swift
//  MConnect
//

import SwiftUI

struct RootView: View {
    @State private var authViewModel = AuthViewModel()

    var body: some View {
        Group {
            switch authViewModel.authState {
            case .signedOut:
                AuthView(authViewModel: authViewModel)
            case .needsProfile:
                NavigationStack {
                    ProfileSetupView(authViewModel: authViewModel)
                }
            case .signedIn:
                MainTabView(authViewModel: authViewModel)
            }
        }
        .overlay {
            if authViewModel.isLoading {
                ProgressView()
            }
        }
        .alert("Error", isPresented: errorAlertBinding) {
            Button("OK", role: .cancel) {
                authViewModel.errorMessage = nil
            }
        } message: {
            Text(authViewModel.errorMessage ?? "")
        }
    }

    private var errorAlertBinding: Binding<Bool> {
        Binding(
            get: { authViewModel.errorMessage != nil },
            set: { if !$0 { authViewModel.errorMessage = nil } }
        )
    }
}

#Preview {
    RootView()
}
