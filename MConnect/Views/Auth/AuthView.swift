//
//  AuthView.swift
//  MConnect
//

import SwiftUI
import UIKit

struct AuthView: View {
    @Bindable var authViewModel: AuthViewModel
    @State private var mode: AuthMode = .signIn

    enum AuthMode {
        case signIn
        case signUp
    }

    var body: some View {
        NavigationStack {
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

                    Group {
                        if let art = UIImage(named: "auth_campus_illustration") {
                            Image(uiImage: art)
                                .resizable()
                                .scaledToFill()
                        } else {
                            DesignerPlaceholderView(
                                slotDescription: "MTECH logo / campus illustration",
                                minHeight: 100,
                                tint: AppTheme.brandMaroon
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 100, maxHeight: 128)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))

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

                    Text("Use your MTECH email (@mtech.edu or @stu.mtec.edu).")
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
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    AuthView(authViewModel: AuthViewModel())
}
