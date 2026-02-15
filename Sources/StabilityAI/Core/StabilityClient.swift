import Foundation

/// Main client for interacting with Stability AI APIs
public final class StabilityClient {
    private let networkManager: NetworkManager
    
    /// V1 API client (legacy)
    public let v1: V1Client
    
    /// V2Beta API client (current)
    public let v2Beta: V2BetaClient
    
    /// Initialize Stability AI client
    /// - Parameter apiKey: Your Stability AI API key from https://platform.stability.ai/account/keys
    public init(apiKey: String) {
        self.networkManager = NetworkManager(apiKey: apiKey)
        self.v1 = V1Client(networkManager: networkManager)
        self.v2Beta = V2BetaClient(networkManager: networkManager)
    }
}
