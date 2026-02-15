import Foundation

/// 3D model data
public struct ThreeDModelData {
    public let data: Data
    public let mimeType: String
    
    public init(data: Data, mimeType: String = "model/gltf-binary") {
        self.data = data
        self.mimeType = mimeType
    }
}

/// 3D API operations
public final class ThreeDAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Generate 3D model from image using Stable Fast 3D
    /// - Parameters:
    ///   - image: Input image
    ///   - textureResolution: Texture resolution (default: 1024)
    ///   - foregroundRatio: Foreground ratio (0.0-1.0, default: 0.85)
    /// - Returns: 3D model data (GLB format)
    public func stableFast3D(
        image: ImageData,
        textureResolution: Int? = nil,
        foregroundRatio: Double? = nil
    ) async throws -> ThreeDModelData {
        guard let url = URL(string: "\(baseURL)/3d/stable-fast-3d") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: image.data, mimeType: image.mimeType)
        
        if let textureResolution = textureResolution {
            formData.addTextField(named: "texture_resolution", value: "\(textureResolution)")
        }
        if let foregroundRatio = foregroundRatio {
            formData.addTextField(named: "foreground_ratio", value: "\(foregroundRatio)")
        }
        
        let bodyData = formData.finalize()
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": "model/gltf-binary"
            ]
        )
        
        return ThreeDModelData(data: data, mimeType: "model/gltf-binary")
    }
}
