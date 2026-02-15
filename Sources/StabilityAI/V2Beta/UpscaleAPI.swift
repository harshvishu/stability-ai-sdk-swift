import Foundation

/// Async upscale generation ID
public struct UpscaleGenerationID: Codable {
    /// Generation ID for fetching results
    public let id: String
}

/// Async upscale result
public struct UpscaleResult: Codable {
    /// Generation ID
    public let id: String
    
    /// Status of the generation
    public let status: String
    
    /// Output image (present when status is "complete")
    public let output: String?
    
    /// Check if generation is complete
    public var isComplete: Bool {
        status == "complete"
    }
    
    /// Convert output to ImageData
    public func toImageData() throws -> ImageData? {
        guard let output = output else { return nil }
        guard let data = Data(base64Encoded: output) else {
            throw StabilityError.invalidImageData(message: "Failed to decode base64 image")
        }
        return ImageData(data: data, mimeType: "image/png")
    }
}

/// Upscale API operations
public final class UpscaleAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    private let poller = AsyncOperationPoller()
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Conservative upscale (synchronous, fast)
    /// - Parameters:
    ///   - image: Image to upscale
    ///   - outputFormat: Output format
    /// - Returns: Upscaled image data
    public func conservative(
        image: ImageData,
        outputFormat: OutputFormat? = nil
    ) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/upscale/conservative") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: image.data, mimeType: image.mimeType)
        
        if let outputFormat = outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
        }
        
        let bodyData = formData.finalize()
        let acceptHeader = outputFormat?.rawValue ?? "image/png"
        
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
    
    /// Start creative upscale (asynchronous, higher quality)
    /// - Parameters:
    ///   - image: Image to upscale
    ///   - prompt: Optional prompt to guide upscaling
    ///   - negativePrompt: Optional negative prompt
    ///   - seed: Optional seed
    ///   - outputFormat: Output format
    /// - Returns: Generation ID for fetching results
    public func creativeStart(
        image: ImageData,
        prompt: String? = nil,
        negativePrompt: String? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) async throws -> UpscaleGenerationID {
        guard let url = URL(string: "\(baseURL)/stable-image/upscale/creative") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: image.data, mimeType: image.mimeType)
        
        if let prompt = prompt {
            formData.addTextField(named: "prompt", value: prompt)
        }
        if let negativePrompt = negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let seed = seed {
            formData.addTextField(named: "seed", value: "\(seed)")
        }
        if let outputFormat = outputFormat {
            formData.addTextField(named: "output_format", value: outputFormat.rawValue)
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
            return try JSONDecoder().decode(UpscaleGenerationID.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Fetch creative upscale result
    /// - Parameter generationID: Generation ID from creativeStart
    /// - Returns: Upscale result with status and optional output
    public func creativeFetch(generationID: String) async throws -> UpscaleResult {
        guard let url = URL(string: "\(baseURL)/stable-image/upscale/creative/result/\(generationID)") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .get,
            headers: ["Accept": "application/json"]
        )
        
        do {
            return try JSONDecoder().decode(UpscaleResult.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Creative upscale with automatic polling (convenience method)
    /// - Parameters:
    ///   - image: Image to upscale
    ///   - prompt: Optional prompt to guide upscaling
    ///   - negativePrompt: Optional negative prompt
    ///   - seed: Optional seed
    ///   - outputFormat: Output format
    ///   - pollingConfiguration: Polling configuration
    /// - Returns: Upscaled image data
    public func creative(
        image: ImageData,
        prompt: String? = nil,
        negativePrompt: String? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil,
        pollingConfiguration: AsyncOperationPoller.Configuration = AsyncOperationPoller.Configuration()
    ) async throws -> ImageData {
        let generationID = try await creativeStart(
            image: image,
            prompt: prompt,
            negativePrompt: negativePrompt,
            seed: seed,
            outputFormat: outputFormat
        )
        
        let result = try await poller.poll(
            fetchOperation: { [weak self] in
                guard let self = self else {
                    throw StabilityError.unknown(message: "UpscaleAPI deallocated")
                }
                return try await self.creativeFetch(generationID: generationID.id)
            },
            isComplete: { $0.isComplete },
            configuration: pollingConfiguration
        )
        
        guard let imageData = try result.toImageData() else {
            throw StabilityError.invalidResponse(message: "No output image in completed result")
        }
        
        return imageData
    }
}
