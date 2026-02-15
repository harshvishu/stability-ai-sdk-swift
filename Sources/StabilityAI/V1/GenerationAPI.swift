import Foundation

/// Generated image artifact
public struct Artifact: Codable {
    /// Base64-encoded image data
    public let base64: String
    
    /// Seed used for generation
    public let seed: UInt32
    
    /// Reason generation finished
    public let finishReason: FinishReason
    
    /// Convert to ImageData
    public func toImageData() throws -> ImageData {
        guard let data = Data(base64Encoded: base64) else {
            throw StabilityError.invalidImageData(message: "Failed to decode base64 image")
        }
        return ImageData(data: data, mimeType: "image/png")
    }
}

/// Generation response containing artifacts
public struct GenerationResponse: Codable {
    /// Generated image artifacts
    public let artifacts: [Artifact]
}

/// Parameters for text-to-image generation
public struct TextToImageParameters {
    public var height: Int?
    public var width: Int?
    public var cfgScale: Double?
    public var clipGuidancePreset: ClipGuidancePreset?
    public var sampler: Sampler?
    public var samples: Int?
    public var seed: UInt32?
    public var steps: Int?
    public var stylePreset: StylePreset?
    
    public init(
        height: Int? = nil,
        width: Int? = nil,
        cfgScale: Double? = nil,
        clipGuidancePreset: ClipGuidancePreset? = nil,
        sampler: Sampler? = nil,
        samples: Int? = nil,
        seed: UInt32? = nil,
        steps: Int? = nil,
        stylePreset: StylePreset? = nil
    ) {
        self.height = height
        self.width = width
        self.cfgScale = cfgScale
        self.clipGuidancePreset = clipGuidancePreset
        self.sampler = sampler
        self.samples = samples
        self.seed = seed
        self.steps = steps
        self.stylePreset = stylePreset
    }
}

/// Parameters for image-to-image generation
public struct ImageToImageParameters {
    public var imageStrength: Double?
    public var initImageMode: InitImageMode?
    public var cfgScale: Double?
    public var clipGuidancePreset: ClipGuidancePreset?
    public var sampler: Sampler?
    public var samples: Int?
    public var seed: UInt32?
    public var steps: Int?
    public var stylePreset: StylePreset?
    
    public init(
        imageStrength: Double? = nil,
        initImageMode: InitImageMode? = nil,
        cfgScale: Double? = nil,
        clipGuidancePreset: ClipGuidancePreset? = nil,
        sampler: Sampler? = nil,
        samples: Int? = nil,
        seed: UInt32? = nil,
        steps: Int? = nil,
        stylePreset: StylePreset? = nil
    ) {
        self.imageStrength = imageStrength
        self.initImageMode = initImageMode
        self.cfgScale = cfgScale
        self.clipGuidancePreset = clipGuidancePreset
        self.sampler = sampler
        self.samples = samples
        self.seed = seed
        self.steps = steps
        self.stylePreset = stylePreset
    }
}

/// Generation API operations
public final class GenerationAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Generate image from text prompt
    /// - Parameters:
    ///   - engineId: Engine ID (e.g., "stable-diffusion-xl-1024-v1-0")
    ///   - prompts: Text prompts with optional weights
    ///   - parameters: Generation parameters
    /// - Returns: Generation response with artifacts
    public func textToImage(
        engineId: String,
        prompts: [TextPrompt],
        parameters: TextToImageParameters = TextToImageParameters()
    ) async throws -> GenerationResponse {
        guard let url = URL(string: "\(baseURL)/generation/\(engineId)/text-to-image") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var requestBody: [String: Any] = [
            "text_prompts": prompts.map { prompt in
                var dict: [String: Any] = ["text": prompt.text]
                if let weight = prompt.weight {
                    dict["weight"] = weight
                }
                return dict
            }
        ]
        
        if let height = parameters.height { requestBody["height"] = height }
        if let width = parameters.width { requestBody["width"] = width }
        if let cfgScale = parameters.cfgScale { requestBody["cfg_scale"] = cfgScale }
        if let clipGuidancePreset = parameters.clipGuidancePreset { requestBody["clip_guidance_preset"] = clipGuidancePreset.rawValue }
        if let sampler = parameters.sampler { requestBody["sampler"] = sampler.rawValue }
        if let samples = parameters.samples { requestBody["samples"] = samples }
        if let seed = parameters.seed { requestBody["seed"] = seed }
        if let steps = parameters.steps { requestBody["steps"] = steps }
        if let stylePreset = parameters.stylePreset { requestBody["style_preset"] = stylePreset.rawValue }
        
        let bodyData = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": "application/json",
                "Accept": "application/json"
            ]
        )
        
        do {
            return try JSONDecoder().decode(GenerationResponse.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Generate image from existing image with text prompt
    /// - Parameters:
    ///   - engineId: Engine ID
    ///   - initImage: Initial image
    ///   - prompts: Text prompts
    ///   - parameters: Generation parameters
    /// - Returns: Generation response with artifacts
    public func imageToImage(
        engineId: String,
        initImage: ImageData,
        prompts: [TextPrompt],
        parameters: ImageToImageParameters = ImageToImageParameters()
    ) async throws -> GenerationResponse {
        guard let url = URL(string: "\(baseURL)/generation/\(engineId)/image-to-image") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        
        for (index, prompt) in prompts.enumerated() {
            formData.addTextField(named: "text_prompts[\(index)][text]", value: prompt.text)
            if let weight = prompt.weight {
                formData.addTextField(named: "text_prompts[\(index)][weight]", value: "\(weight)")
            }
        }
        
        formData.addFileField(named: "init_image", data: initImage.data, mimeType: initImage.mimeType)
        
        if let imageStrength = parameters.imageStrength {
            formData.addTextField(named: "image_strength", value: "\(imageStrength)")
        }
        if let initImageMode = parameters.initImageMode {
            formData.addTextField(named: "init_image_mode", value: initImageMode.rawValue)
        }
        if let cfgScale = parameters.cfgScale {
            formData.addTextField(named: "cfg_scale", value: "\(cfgScale)")
        }
        if let sampler = parameters.sampler {
            formData.addTextField(named: "sampler", value: sampler.rawValue)
        }
        if let samples = parameters.samples {
            formData.addTextField(named: "samples", value: "\(samples)")
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let steps = parameters.steps {
            formData.addTextField(named: "steps", value: "\(steps)")
        }
        
        let bodyData = formData.finalize()
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": "application/json"
            ]
        )
        
        do {
            return try JSONDecoder().decode(GenerationResponse.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Upscale an image
    /// - Parameters:
    ///   - engineId: Upscaler engine ID (e.g., "esrgan-v1-x2plus")
    ///   - image: Image to upscale
    ///   - width: Target width (optional)
    ///   - height: Target height (optional)
    /// - Returns: Generation response with upscaled image
    public func upscale(
        engineId: String,
        image: ImageData,
        width: Int? = nil,
        height: Int? = nil
    ) async throws -> GenerationResponse {
        guard let url = URL(string: "\(baseURL)/generation/\(engineId)/image-to-image/upscale") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: image.data, mimeType: image.mimeType)
        
        if let width = width {
            formData.addTextField(named: "width", value: "\(width)")
        }
        if let height = height {
            formData.addTextField(named: "height", value: "\(height)")
        }
        
        let bodyData = formData.finalize()
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": "application/json"
            ]
        )
        
        do {
            return try JSONDecoder().decode(GenerationResponse.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Modify image using mask
    /// - Parameters:
    ///   - engineId: Engine ID
    ///   - initImage: Initial image
    ///   - maskSource: Source of the mask
    ///   - maskImage: Mask image (required for MASK_IMAGE_WHITE/BLACK)
    ///   - prompts: Text prompts
    ///   - parameters: Generation parameters
    /// - Returns: Generation response with modified image
    public func masking(
        engineId: String,
        initImage: ImageData,
        maskSource: MaskSource,
        maskImage: ImageData? = nil,
        prompts: [TextPrompt],
        parameters: ImageToImageParameters = ImageToImageParameters()
    ) async throws -> GenerationResponse {
        guard let url = URL(string: "\(baseURL)/generation/\(engineId)/image-to-image/masking") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        
        for (index, prompt) in prompts.enumerated() {
            formData.addTextField(named: "text_prompts[\(index)][text]", value: prompt.text)
            if let weight = prompt.weight {
                formData.addTextField(named: "text_prompts[\(index)][weight]", value: "\(weight)")
            }
        }
        
        formData.addFileField(named: "init_image", data: initImage.data, mimeType: initImage.mimeType)
        formData.addTextField(named: "mask_source", value: maskSource.rawValue)
        
        if let maskImage = maskImage {
            formData.addFileField(named: "mask_image", data: maskImage.data, mimeType: maskImage.mimeType)
        }
        
        if let cfgScale = parameters.cfgScale {
            formData.addTextField(named: "cfg_scale", value: "\(cfgScale)")
        }
        if let sampler = parameters.sampler {
            formData.addTextField(named: "sampler", value: sampler.rawValue)
        }
        if let samples = parameters.samples {
            formData.addTextField(named: "samples", value: "\(samples)")
        }
        if let seed = parameters.seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let steps = parameters.steps {
            formData.addTextField(named: "steps", value: "\(steps)")
        }
        
        let bodyData = formData.finalize()
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .post,
            body: bodyData,
            headers: [
                "Content-Type": formData.contentType,
                "Accept": "application/json"
            ]
        )
        
        do {
            return try JSONDecoder().decode(GenerationResponse.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
}
