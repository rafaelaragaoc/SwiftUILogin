//
//  User.swift
//  SwiftUILogin
//
//  Created by Rafael on 03/02/26.
//
import Foundation

// MARK: - Domain Entity
struct User: Equatable {
    let id: UUID
    let email: Email
    let name: String
    let createdAt: Date
    
    init(id: UUID = UUID(), email: Email, name: String, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.name = name
        self.createdAt = createdAt
    }
}

// MARK: - Value Object
struct Email: Equatable {
    let value: String
    
    init(_ value: String) throws {
        guard Self.isValid(value) else {
            throw EmailError.invalidFormat
        }
        self.value = value.lowercased()
    }
    
    private static func isValid(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: email)
    }
}

enum EmailError: Error, Equatable {
    case invalidFormat
}

// MARK: - Value Object
struct Password: Equatable {
    let value: String
    
    init(_ value: String) throws {
        guard Self.isValid(value) else {
            throw PasswordError.invalidFormat
        }
        self.value = value
    }
    
    private static func isValid(_ password: String) -> Bool {
        // Mínimo 8 caracteres, 1 maiúscula, 1 minúscula, 1 número
        let passwordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).{8,}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", passwordRegex)
        return predicate.evaluate(with: password)
    }
}

enum PasswordError: Error, Equatable {
    case invalidFormat
}
