//
//  ContentView.swift
//  LoginByHands
//
//  Created by lucas on 18/10/25.
//

import SwiftUI
import LocalAuthentication

struct ContentView: View {
    @State private var isAuthenticated = false
    @State private var statusMessage: String?

    var body: some View {
        ZStack {
            LinearGradient(colors: [.mint.opacity(0.25), .blue.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Image(systemName: isAuthenticated ? "checkmark.seal.fill" : "faceid")
                        .font(.system(size: 56, weight: .semibold))
                        .foregroundStyle(.tint)

                    Text(isAuthenticated ? "Bem-vindo" : "Entrar")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(isAuthenticated ? "Autenticado com Face ID" : "Use o Face ID para entrar")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if !isAuthenticated {
                    Button(action: authenticate) {
                        Label("Entrar com Face ID", systemImage: "faceid")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(.accentColor)
                    .accessibilityLabel("Entrar com Face ID")
                } else {
                    VStack(spacing: 16) {
                        Text("Você está autenticado")
                            .font(.title3)
                            .fontWeight(.semibold)

                        Button("Sair") {
                            withAnimation { isAuthenticated = false }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }

                if let status = statusMessage {
                    Text(status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .transition(.opacity)
                }
            }
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding()
        }
    }

    private func authenticate() {
        let context = LAContext()
        context.localizedCancelTitle = "Cancelar"
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Autentique-se para entrar com Face ID."
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, evaluationError in
                DispatchQueue.main.async {
                    if success {
                        withAnimation { isAuthenticated = true }
                        statusMessage = nil
                    } else {
                        statusMessage = evaluationError?.localizedDescription ?? "Não foi possível autenticar."
                    }
                }
            }
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            let reason = "Autentique-se para entrar."
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, evaluationError in
                DispatchQueue.main.async {
                    if success {
                        withAnimation { isAuthenticated = true }
                        statusMessage = nil
                    } else {
                        statusMessage = evaluationError?.localizedDescription ?? "Não foi possível autenticar."
                    }
                }
            }
        } else {
            DispatchQueue.main.async {
                statusMessage = "Este dispositivo não suporta Face ID/Touch ID."
            }
        }
    }
}

#Preview {
    ContentView()
}
