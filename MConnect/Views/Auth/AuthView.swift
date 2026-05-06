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
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "Mountainland Technical College",
                    title: "MTech Connect Hub",
                    subtitle: "Share job leads, showcase work, find teammates, and join campus events open to every program.",
                    category: nil,
                    minHeight: 220,
                    slotDescription: nil
                )

                DesignerPlaceholderView(
                    slotDescription: "MTECH logo / campus illustration",
                    minHeight: 100,
                    tint: AppTheme.brandMaroon
                )

                VStack(spacing: AppTheme.Spacing.md) {
                    Picker("Mode", selection: $mode) {
                        Text("Sign In").tag(AuthMode.signIn)
                        Text("Sign Up").tag(AuthMode.signUp)
                    }
                    .pickerStyle(.segmented)
                    .tint(AppTheme.brandMaroon)

                    if mode == .signIn {
                        SignInView(authViewModel: authViewModel)
                    } else {
                        SignUpView(authViewModel: authViewModel)
                    }
                }
                .padding(AppTheme.Spacing.lg)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                        .strokeBorder(AppTheme.brandChromeOutline, lineWidth: 1)
                )

                Text("Use your MTECH email \(FirebaseManager.mtechEmailSuffix).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.md)
            }
            .padding(.horizontal, AppTheme.screenPadding)
            .padding(.top, AppTheme.Spacing.xs)
            .padding(.bottom, AppTheme.Layout.scrollBottomInset)
        }
        .scrollIndicators(.hidden)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview {
    AuthView(authViewModel: AuthViewModel())
}
