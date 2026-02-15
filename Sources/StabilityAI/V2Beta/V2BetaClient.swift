import Foundation

/// V2Beta API client (current endpoints)
public final class V2BetaClient {
    private let networkManager: NetworkManager
    private let baseURL = "https://api.stability.ai/v2beta"
    
    /// Image generation operations
    public let generate: GenerateAPI
    
    /// Image editing operations
    public let edit: EditAPI
    
    /// Image upscaling operations
    public let upscale: UpscaleAPI
    
    /// Control-based generation operations
    public let control: ControlAPI
    
    /// 3D generation operations
    public let threeD: ThreeDAPI
    
    /// Video generation operations
    public let video: VideoAPI
    
    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
        self.generate = GenerateAPI(networkManager: networkManager, baseURL: baseURL)
        self.edit = EditAPI(networkManager: networkManager, baseURL: baseURL)
        self.upscale = UpscaleAPI(networkManager: networkManager, baseURL: baseURL)
        self.control = ControlAPI(networkManager: networkManager, baseURL: baseURL)
        self.threeD = ThreeDAPI(networkManager: networkManager, baseURL: baseURL)
        self.video = VideoAPI(networkManager: networkManager, baseURL: baseURL)
    }
}
