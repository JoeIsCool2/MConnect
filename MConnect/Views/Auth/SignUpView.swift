//
//  SignUpView.swift
//  MConnect
//

import SwiftUI

struct SignUpView: View {
    @Bindable var authViewModel: AuthViewModel
    @AppStorage("rememberedEmail") private var rememberedEmail = ""
    @AppStorage("rememberedPassword") private var rememberedPassword = ""
    @State private var email = ""
    @State private var password = ""

    private enum Field: Hashable {
        case email, password
    }

    @FocusState private var focusedField: Field?

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg - 2) {
            VStack(alignment: .leading, spacing: AppTheme.Field.labelSpacing) {
                Text("MTECH email")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("", text: $email)
                    .focused($focusedField, equals: .email)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .password }
                    .padding(.horizontal, AppTheme.Field.horizontalPadding)
                    .padding(.vertical, AppTheme.Field.verticalPadding)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous)
                            .strokeBorder(AppTheme.brandChromeOutline, lineWidth: 1)
                    )
            }
            VStack(alignment: .leading, spacing: AppTheme.Field.labelSpacing) {
                Text("Password")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                SecureField("", text: $password)
                    .focused($focusedField, equals: .password)
                    .textContentType(.newPassword)
                    .submitLabel(.go)
                    .onSubmit { Task { await performSignUp() } }
                    .padding(.horizontal, AppTheme.Field.horizontalPadding)
                    .padding(.vertical, AppTheme.Field.verticalPadding)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.Field.cornerRadius, style: .continuous)
                            .strokeBorder(AppTheme.brandChromeOutline, lineWidth: 1)
                    )
            }
            Button {
                Task { await performSignUp() }
            } label: {
                Text("Create account")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(AppTheme.brandMaroon)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
        .onAppear {
            if email.isEmpty {
                email = rememberedEmail
            }
            if password.isEmpty {
                password = rememberedPassword
            }
        }
    }

    private func performSignUp() async {
        await authViewModel.signUp(email: email, password: password)
        if authViewModel.errorMessage == nil {
            rememberedEmail = email
            rememberedPassword = password
        }
    }
}

#Preview {
    SignUpView(authViewModel: AuthViewModel())
}
