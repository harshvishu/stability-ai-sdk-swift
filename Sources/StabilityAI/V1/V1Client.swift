import Foundation

/// V1 API client (legacy endpoints)
public final class V1Client {
    private let networkManager: NetworkManager
    private let baseURL = "https://api.stability.ai/v1"
    
    /// User account operations
    public let user: UserAPI
    
    /// Engine listing operations
    public let engines: EnginesAPI
    
    /// Image generation operations
    public let generation: GenerationAPI
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
        self.user = UserAPI(networkManager: networkManager, baseURL: baseURL)
        self.engines = EnginesAPI(networkManager: networkManager, baseURL: baseURL)
        self.generation = GenerationAPI(networkManager: networkManager, baseURL: baseURL)
    }
}
