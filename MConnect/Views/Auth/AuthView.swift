//
//  AuthView.swift
//  MConnect
//

import SwiftUI

struct AuthView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var mode: AuthMode = .signIn

    enum AuthMode {
        case signIn
        case signUp
    }

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Image(systemName: "person.3.sequence.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(.tint)
                Text("MTech Connect Hub")
                    .font(.title2.weight(.semibold))
                Text("Connect across programs")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 14) {
                Picker("Mode", selection: $mode) {
                    Text("Sign In").tag(AuthMode.signIn)
                    Text("Sign Up").tag(AuthMode.signUp)
                }
                .pickerStyle(.segmented)

                if mode == .signIn {
                    SignInView(authViewModel: authViewModel)
                } else {
                    SignUpView(authViewModel: authViewModel)
                }
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

            Text("Mtech email (\(FirebaseManager.mtechEmailSuffix)) required.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(20)
    }
}

#Preview {
    AuthView(authViewModel: AuthViewModel())
}
