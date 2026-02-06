//
//  LoginView.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//

import SwiftUI

struct LoginView: View {
    @StateObject var viewModel: LoginViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 20) {
                    // Logo ou Título
                    Text("Bem-vindo")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .accessibilityIdentifier("welcomeTitle")
                    
                    // Email Field
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Email", text: $viewModel.email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textContentType(.emailAddress)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            .accessibilityIdentifier("emailTextField")
                        
                        if let error = viewModel.emailError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .accessibilityIdentifier("emailError")
                        }
                    }
                    .padding(.horizontal)
                    
                    // Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        SecureField("Senha", text: $viewModel.password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textContentType(.password)
                            .accessibilityIdentifier("passwordTextField")
                        
                        if let error = viewModel.passwordError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .accessibilityIdentifier("passwordError")
                        }
                    }
                    .padding(.horizontal)
                    
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding()
                            .accessibilityIdentifier("generalError")
                    }
                    
                    // Login Button
                    Button(action: {
                        viewModel.login()
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .accessibilityIdentifier("loadingIndicator")
                            }
                            Text("Entrar")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.isFormValid ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isLoading)
                    .padding(.horizontal)
                    .accessibilityIdentifier("loginButton")
                    
                    Spacer()
                }
                .padding(.top, 50)
                .navigationTitle("Login")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

// MARK: - Preview
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        let mockAPIService = MockAPIService()
        let mockTokenStorage = MockTokenStorage()
        let mockUserRepository = MockUserRepository()
        
        let authRepository = RemoteAuthenticationRepository(apiService: mockAPIService)
        let loginUseCase = LoginUseCase(
            authRepository: authRepository,
            tokenStorage: mockTokenStorage,
            userRepository: mockUserRepository
        )
        let viewModel = LoginViewModel(loginUseCase: loginUseCase)
        
        return LoginView(viewModel: viewModel)
    }
}

// MARK: - Mocks for Preview
class MockAPIService: APIService {
    func request<T>(_ endpoint: APIEndpoint) async throws -> T where T : Decodable {
        throw AuthError.unknown
    }
}

class MockTokenStorage: TokenStorage {
    func save(token: AuthToken) throws {}
    func retrieve() throws -> AuthToken? { nil }
    func delete() throws {}
}

class MockUserRepository: UserRepository {
    func getCurrentUser() async throws -> User {
        throw AuthError.unknown
    }
}
