import Foundation

/// User account information
public struct Account: Codable {
    /// User email address
    public let email: String
    
    /// User ID
    public let id: String
    
    /// User organizations
    public let organizations: [Organization]
    
    /// Profile picture URL
    public let profilePicture: String?
    
    enum CodingKeys: String, CodingKey {
        case email, id, organizations
        case profilePicture = "profile_picture"
    }
}

/// Organization information
public struct Organization: Codable {
    /// Organization ID
    public let id: String
    
    /// Organization name
    public let name: String
    
    /// User's role in the organization
    public let role: String
    
    /// Whether this is the default organization
    public let isDefault: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, role
        case isDefault = "is_default"
    }
}

/// Account balance information
public struct Balance: Codable {
    /// Available credits
    public let credits: Double
}

/// User API operations
public final class UserAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Get account information
    /// - Returns: Account details including email, ID, and organizations
    /// - Throws: StabilityError if the request fails
    public func getAccount() async throws -> Account {
        guard let url = URL(string: "\(baseURL)/user/account") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .get,
            headers: ["Accept": "application/json"]
        )
        
        do {
            return try JSONDecoder().decode(Account.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Get account balance
    /// - Returns: Current credit balance
    /// - Throws: StabilityError if the request fails
    public func getBalance() async throws -> Balance {
        guard let url = URL(string: "\(baseURL)/user/balance") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .get,
            headers: ["Accept": "application/json"]
        )
        
        do {
            return try JSONDecoder().decode(Balance.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
}
