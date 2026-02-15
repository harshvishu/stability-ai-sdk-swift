import Foundation

/// Parameters for Stable Image Ultra generation
public struct UltraParameters {
    public var prompt: String
    public var negativePrompt: String?
    public var aspectRatio: AspectRatio?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        prompt: String,
        negativePrompt: String? = nil,
        aspectRatio: AspectRatio? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.aspectRatio = aspectRatio
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for Stable Image Core generation
public struct CoreParameters {
    public var prompt: String
    public var negativePrompt: String?
    public var aspectRatio: AspectRatio?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    public var stylePreset: StylePreset?
    
    public init(
        prompt: String,
        negativePrompt: String? = nil,
        aspectRatio: AspectRatio? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil,
        stylePreset: StylePreset? = nil
    ) {
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.aspectRatio = aspectRatio
        self.seed = seed
        self.outputFormat = outputFormat
        self.stylePreset = stylePreset
    }
}

/// Parameters for SD3 text-to-image generation
public struct SD3TextToImageParameters {
    public var prompt: String
    public var negativePrompt: String?
    public var aspectRatio: AspectRatio?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    public var model: SD3Model?
    
    public init(
        prompt: String,
        negativePrompt: String? = nil,
        aspectRatio: AspectRatio? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil,
        model: SD3Model? = nil
    ) {
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.aspectRatio = aspectRatio
        self.seed = seed
        self.outputFormat = outputFormat
        self.model = model
    }
}

/// Parameters for SD3 image-to-image generation
public struct SD3ImageToImageParameters {
    public var image: ImageData
    public var prompt: String
    public var negativePrompt: String?
    public var strength: Double?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    public var model: SD3Model?
    
    public init(
        image: ImageData,
        prompt: String,
        negativePrompt: String? = nil,
        strength: Double? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil,
        model: SD3Model? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.strength = strength
        self.seed = seed
        self.outputFormat = outputFormat
        self.model = model
    }
}

/// SD3 model options
public enum SD3Model: String {
    case sd3Large = "sd3-large"
    case sd3LargeTurbo = "sd3-large-turbo"
    case sd3Medium = "sd3-medium"
}

/// Generate API operations
public final class GenerateAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Generate image using Stable Image Ultra (highest quality)
    /// - Parameter parameters: Generation parameters
    /// - Returns: Generated image data
    public func ultra(parameters: UltraParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/generate/ultra") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let aspectRatio = parameters.aspectRatio {
            formData.addTextField(named: "aspect_ratio", value: aspectRatio.rawValue)
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let outputFormat = parameters.outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
        }
        
        let bodyData = formData.finalize()
        let acceptHeader = parameters.outputFormat?.rawValue ?? "image/png"
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": acceptHeader
            ]
        )
        
        return ImageData(data: data, mimeType: acceptHeader)
    }
    
    /// Generate image using Stable Image Core (optimized for speed and cost)
    /// - Parameter parameters: Generation parameters
    /// - Returns: Generated image data
    public func core(parameters: CoreParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/generate/core") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let aspectRatio = parameters.aspectRatio {
            formData.addTextField(named: "aspect_ratio", value: aspectRatio.rawValue)
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let outputFormat = parameters.outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
        }
        if let stylePreset = parameters.stylePreset {
            formData.addTextField(named: "style_preset", value: stylePreset.rawValue)
        }
        
        let bodyData = formData.finalize()
        let acceptHeader = parameters.outputFormat?.rawValue ?? "image/png"
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": acceptHeader
            ]
        )
        
        return ImageData(data: data, mimeType: acceptHeader)
    }
    
    /// Generate image using Stable Diffusion 3 (text-to-image)
    /// - Parameter parameters: Generation parameters
    /// - Returns: Generated image data
    public func sd3TextToImage(parameters: SD3TextToImageParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/generate/sd3") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addTextField(named: "prompt", value: parameters.prompt)
        formData.addTextField(named: "mode", value: "text-to-image")
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let aspectRatio = parameters.aspectRatio {
            formData.addTextField(named: "aspect_ratio", value: aspectRatio.rawValue)
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let outputFormat = parameters.outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
        }
        if let model = parameters.model {
            formData.addTextField(named: "model", value: model.rawValue)
        }
        
        let bodyData = formData.finalize()
        let acceptHeader = parameters.outputFormat?.rawValue ?? "image/png"
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": acceptHeader
            ]
        )
        
        return ImageData(data: data, mimeType: acceptHeader)
    }
    
    /// Generate image using Stable Diffusion 3 (image-to-image)
    /// - Parameter parameters: Generation parameters
    /// - Returns: Generated image data
    public func sd3ImageToImage(parameters: SD3ImageToImageParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/generate/sd3") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addTextField(named: "prompt", value: parameters.prompt)
        formData.addTextField(named: "mode", value: "image-to-image")
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let strength = parameters.strength {
            formData.addTextField(named: "strength", value: "\(strength)")
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let outputFormat = parameters.outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
        }
        if let model = parameters.model {
            formData.addTextField(named: "model", value: model.rawValue)
        }
        
        let bodyData = formData.finalize()
        let acceptHeader = parameters.outputFormat?.rawValue ?? "image/png"
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": acceptHeader
            ]
        )
        
        return ImageData(data: data, mimeType: acceptHeader)
    }
}
