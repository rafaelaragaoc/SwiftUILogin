//
//  LoginUseCase.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//

import Foundation

// MARK: - Use Case Protocol
protocol UseCase {
    associatedtype Input
    associatedtype Output
    
    func execute(_ input: Input) async throws -> Output
}

// MARK: - Login Use Case (Single Responsibility)
final class LoginUseCase: UseCase {
    typealias Input = LoginInput
    typealias Output = User
    
    private let authRepository: AuthenticationRepository
    private let tokenStorage: TokenStorage
    private let userRepository: UserRepository
    
    init(
        authRepository: AuthenticationRepository,
        tokenStorage: TokenStorage,
        userRepository: UserRepository
    ) {
        self.authRepository = authRepository
        self.tokenStorage = tokenStorage
        self.userRepository = userRepository
    }
    
    func execute(_ input: LoginInput) async throws -> User {
        // 1. Fazer login e obter token
        let token = try await authRepository.login(
            email: input.email,
            password: input.password
        )
        
        // 2. Salvar token
        try tokenStorage.save(token: token)
        
        // 3. Buscar dados do usuário
        let user = try await userRepository.getCurrentUser()
        
        return user
    }
}

struct LoginInput {
    let email: Email
    let password: Password
}

// MARK: - User Repository Protocol
protocol UserRepository {
    func getCurrentUser() async throws -> User
}

// MARK: - Logout Use Case
final class LogoutUseCase: UseCase {
    typealias Input = Void
    typealias Output = Void
    
    private let authRepository: AuthenticationRepository
    private let tokenStorage: TokenStorage
    
    init(
        authRepository: AuthenticationRepository,
        tokenStorage: TokenStorage
    ) {
        self.authRepository = authRepository
        self.tokenStorage = tokenStorage
    }
    
    func execute(_ input: Void) async throws {
        // 1. Fazer logout no servidor
        try await authRepository.logout()
        
        // 2. Deletar token local
        try tokenStorage.delete()
    }
}
