//
//  SignUpView.swift
//  MConnect
//

import SwiftUI

struct SignUpView: View {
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
                .textContentType(.newPassword)
            Button("Create account") {
                Task {
                    await authViewModel.signUp(email: email, password: password)
                }
            }
        }
    }
}

#Preview {
    SignUpView(authViewModel: AuthViewModel())
}
