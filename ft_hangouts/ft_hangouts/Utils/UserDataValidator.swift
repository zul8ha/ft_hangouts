//
//  UserDataValidator.swift
//  ft_hangouts
//
//  Created by Zuleykha Pavlichenkova on 14.10.2023.
//  Copyright © 2023 Zuleykha Pavlichenkova. All rights reserved.
//

import Foundation

enum Patterns {
    case emailValidating
    case phoneValidating
    case userNameValidating
    
    var pattern: String {
        switch self {
        case .userNameValidating:
            return #"^[a-zA-Z-]+$"#
        case .emailValidating:
            return #"\A[^\s@]+@[^\s@]+\.[^\s@]+\z"# // basic check
        case .phoneValidating:
            return #"\A\+?[0-9]{7,15}\z"#
        }
    }
}

protocol UserDataValidating {
    func validate(userName: String) -> Bool
    func validate(email: String) -> Bool
    func validate(phone: String) -> Bool
}

final class UserDataValidator: UserDataValidating {
    
    func validate(userName: String) -> Bool {
        let name = userName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !name.isEmpty, name.count <= 100 else {
            return false
        }
        
        guard name.contains(where: { $0.isLetter } ) else {
            return false
        }
        
        return name.allSatisfy {
            $0.isLetter ||
            $0 == " " ||
            $0 == "-" ||
            $0 == "`" ||
            $0 == "'"
        }
    }
    
    func validate(email: String) -> Bool {
        return validate(value: email, pattern: Patterns.emailValidating.pattern)
    }
    
    func normalize(phone: String) -> String {
        let separators = CharacterSet.whitespacesAndNewlines // +31 (6) 1234-5678
            .union(CharacterSet(charactersIn: "-()."))
        return phone
            .components(separatedBy: separators)
            .joined()                                        // +31612345678
    }

    func validate(phone: String) -> Bool {
        let normalizedPhone = normalize(phone: phone)
        return validate(
            value: normalizedPhone,
            pattern: Patterns.phoneValidating.pattern
        )
    }
    
    private func validate(value: String, pattern: String) -> Bool {
        let result = value.range(
            of: pattern,
            options: .regularExpression
        )
        return result != nil
    }

}
