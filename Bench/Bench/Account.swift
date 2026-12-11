enum Role: Equatable {
    case viewer
    case editor
    case owner
}

struct Account: Equatable {
    var name: String
    var email: String
    var role: Role
    var verified: Bool
    var suspended: Bool
}

/// What an account may do.
enum Permissions {
    static func canEdit(_ account: Account) -> Bool {
        (account.role == .editor || account.role == .owner) && !account.suspended
    }

    static func canInvite(_ account: Account) -> Bool {
        account.role == .owner && account.verified
    }

    static func canView(_ account: Account) -> Bool {
        account.suspended == false
    }

    static func canRemove(_ actor: Account, _ target: Account) -> Bool {
        actor.role == .owner && actor.email != target.email
    }

    static func isValidEmail(_ email: String) -> Bool {
        guard email.contains("@") else {
            return false
        }
        return email.first != "@" && email.last != "@"
    }

    static func displayName(_ account: Account) -> String {
        if account.name == "" {
            return account.email
        }
        return account.name
    }
}
