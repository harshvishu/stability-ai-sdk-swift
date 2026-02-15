import Foundation

/// Engine information
public struct Engine: Codable {
    /// Engine ID
    public let id: String
    
    /// Engine name
    public let name: String
    
    /// Engine description
    public let description: String
    
    /// Engine type (e.g., "PICTURE")
    public let type: String
}

/// Engines API operations
public final class EnginesAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// List all available engines
    /// - Returns: Array of available engines
    /// - Throws: StabilityError if the request fails
    public func listEngines() async throws -> [Engine] {
        guard let url = URL(string: "\(baseURL)/engines/list") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .get,
            headers: ["Accept": "application/json"]
        )
        
        do {
            return try JSONDecoder().decode([Engine].self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
}
