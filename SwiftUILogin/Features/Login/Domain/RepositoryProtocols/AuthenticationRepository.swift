//
//  AuthRepository.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//


import Foundation

// MARK: - Repository Protocol (Interface Segregation & Dependency Inversion)
protocol AuthenticationRepository {
    func login(email: Email, password: Password) async throws -> AuthToken
    func logout() async throws
}

// MARK: - Token Storage Protocol
protocol TokenStorage {
    func save(token: AuthToken) throws
    func retrieve() throws -> AuthToken?
    func delete() throws
}

// MARK: - Domain Models
struct AuthToken: Equatable, Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: TimeInterval
    let tokenType: String
    
    var isExpired: Bool {
        // Implementação simplificada
        return false
    }
}

// MARK: - Domain Errors
enum AuthError: Error, Equatable {
    case invalidCredentials
    case networkError(String)
    case serverError(Int)
    case tokenExpired
    case unknown
    case decodingError
}
