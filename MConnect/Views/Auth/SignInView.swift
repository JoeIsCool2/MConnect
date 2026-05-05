//
//  SignInView.swift
//  MConnect
//

import SwiftUI

struct SignInView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            TextField("Mtech email", text: $email)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            SecureField("Password", text: $password)
                .textContentType(.password)
            Button("Sign In") {
                Task {
                    await authViewModel.signIn(email: email, password: password)
                }
            }
        }
    }
}

#Preview {
    SignInView(authViewModel: AuthViewModel())
}
