//
//  Remoteauthrepository.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//

import Foundation

// MARK: - Auth Repository Implementation
final class RemoteAuthenticationRepository: AuthenticationRepository {
    private let apiService: APIService
    
    init(apiService: APIService) {
        self.apiService = apiService
    }
    
    func login(email: Email, password: Password) async throws -> AuthToken {
        let loginRequest = LoginRequest(
            email: email.value,
            password: password.value
        )
        
        guard let body = try? JSONEncoder().encode(loginRequest) else {
            throw AuthError.unknown
        }
        
        let endpoint = APIEndpoint(
            path: "/auth/login",
            method: .post,
            headers: ["Content-Type": "application/json"],
            body: body
        )
        
        let response: LoginResponse = try await apiService.request(endpoint)
        
        return AuthToken(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            expiresIn: response.expiresIn,
            tokenType: response.tokenType
        )
    }
    
    func logout() async throws {
        let endpoint = APIEndpoint(
            path: "/auth/logout",
            method: .post,
            headers: ["Content-Type": "application/json"],
            body: nil
        )
        
        let _: EmptyResponse = try await apiService.request(endpoint)
    }
}
