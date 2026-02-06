//
//  Loginviewmodel.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//

import Foundation
import SwiftUI

// MARK: - Login View Model
@MainActor
final class LoginViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isAuthenticated: Bool = false
    
    // MARK: - Validation States
    @Published var emailError: String?
    @Published var passwordError: String?
    
    var isFormValid: Bool {
        emailError == nil &&
        passwordError == nil &&
        !email.isEmpty &&
        !password.isEmpty
    }
    
    // MARK: - Dependencies
    private let loginUseCase: LoginUseCase
    private var validationTask: Task<Void, Never>?
    
    // MARK: - Initialization
    init(loginUseCase: LoginUseCase) {
        self.loginUseCase = loginUseCase
        setupValidation()
    }
    
    // MARK: - Private Methods
    private func setupValidation() {
        // Email validation usando Task
        validationTask = Task { [weak self] in
            guard let self = self else { return }
            
            for await value in self.$email.values {
                // Debounce manual
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s
                
                guard !Task.isCancelled else { return }
                
                if value.isEmpty {
                    self.emailError = nil
                } else {
                    do {
                        _ = try Email(value)
                        self.emailError = nil
                    } catch {
                        self.emailError = "Email inválido"
                    }
                }
            }
        }
        
        // Password validation usando Task
        Task { [weak self] in
            guard let self = self else { return }
            
            for await value in self.$password.values {
                // Debounce manual
                try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s
                
                guard !Task.isCancelled else { return }
                
                if value.isEmpty {
                    self.passwordError = nil
                } else {
                    do {
                        _ = try Password(value)
                        self.passwordError = nil
                    } catch {
                        self.passwordError = "Senha deve ter 8+ caracteres, 1 maiúscula, 1 minúscula e 1 número"
                    }
                }
            }
        }
    }
    
    // MARK: - Public Methods
    func login() {
        guard isFormValid else {
            errorMessage = "Por favor, preencha todos os campos corretamente"
            return
        }
        
        Task {
            isLoading = true
            errorMessage = nil
            
            do {
                let emailValue = try Email(email)
                let passwordValue = try Password(password)
                let input = LoginInput(email: emailValue, password: passwordValue)
                
                let user = try await loginUseCase.execute(input)
                
                isAuthenticated = true
                print("Login bem-sucedido: \(user.name)")
                
            } catch let error as AuthError {
                handleError(error)
            } catch {
                errorMessage = "Dados inválidos"
            }
            
            isLoading = false
        }
    }
    
    private func handleError(_ error: AuthError) {
        switch error {
        case .invalidCredentials:
            errorMessage = "Email ou senha incorretos"
        case .networkError(let message):
            errorMessage = "Erro de rede: \(message)"
        case .serverError(let code):
            errorMessage = "Erro no servidor (código: \(code))"
        case .tokenExpired:
            errorMessage = "Sessão expirada"
        case .decodingError:
            errorMessage = "Erro ao processar resposta"
        case .unknown:
            errorMessage = "Erro desconhecido"
        }
    }
    
    deinit {
        validationTask?.cancel()
    }
}
