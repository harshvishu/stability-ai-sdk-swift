import Foundation

/// Video generation ID
public struct VideoGenerationID: Codable {
    /// Generation ID for fetching results
    public let id: String
}

/// Video generation result
public struct VideoResult: Codable {
    /// Generation ID
    public let id: String
    
    /// Status of the generation
    public let status: String
    
    /// Output video (present when status is "complete")
    public let video: String?
    
    /// Check if generation is complete
    public var isComplete: Bool {
        status == "complete"
    }
    
    /// Convert output to video data
    public func toVideoData() throws -> Data? {
        guard let video = video else { return nil }
        guard let data = Data(base64Encoded: video) else {
            throw StabilityError.invalidImageData(message: "Failed to decode base64 video")
        }
        return data
    }
}

/// Video data
public struct VideoData {
    public let data: Data
    public let mimeType: String
    
    public init(data: Data, mimeType: String = "video/mp4") {
        self.data = data
        self.mimeType = mimeType
    }
}

/// Video API operations
public final class VideoAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    private let poller = AsyncOperationPoller()
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Start image-to-video generation
    /// - Parameters:
    ///   - image: Input image
    ///   - cfgScale: CFG scale (default: 1.8)
    ///   - motionBucketId: Motion bucket ID (default: 127)
    ///   - seed: Optional seed
    /// - Returns: Generation ID for fetching results
    public func imageToVideoStart(
        image: ImageData,
        cfgScale: Double? = nil,
        motionBucketId: Int? = nil,
        seed: UInt32? = nil
    ) async throws -> VideoGenerationID {
        guard let url = URL(string: "\(baseURL)/image-to-video") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: image.data, mimeType: image.mimeType)
        
        if let cfgScale = cfgScale {
            formData.addTextField(named: "cfg_scale", value: "\(cfgScale)")
        }
        if let motionBucketId = motionBucketId {
            formData.addTextField(named: "motion_bucket_id", value: "\(motionBucketId)")
        }
        if let seed = seed {
            formData.addTextField(named: "seed", value: "\(seed)")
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
            return try JSONDecoder().decode(VideoGenerationID.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Fetch image-to-video result
    /// - Parameter generationID: Generation ID from imageToVideoStart
    /// - Returns: Video result with status and optional output
    public func imageToVideoFetch(generationID: String) async throws -> VideoResult {
        guard let url = URL(string: "\(baseURL)/image-to-video/result/\(generationID)") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        let (data, _) = try await networkManager.request(
            url: url,
            method: .get,
            headers: ["Accept": "application/json"]
        )
        
        do {
            return try JSONDecoder().decode(VideoResult.self, from: data)
        } catch {
            throw StabilityError.decodingError(error)
        }
    }
    
    /// Image-to-video with automatic polling (convenience method)
    /// - Parameters:
    ///   - image: Input image
    ///   - cfgScale: CFG scale
    ///   - motionBucketId: Motion bucket ID
    ///   - seed: Optional seed
    ///   - pollingConfiguration: Polling configuration
    /// - Returns: Generated video data
    public func imageToVideo(
        image: ImageData,
        cfgScale: Double? = nil,
        motionBucketId: Int? = nil,
        seed: UInt32? = nil,
        pollingConfiguration: AsyncOperationPoller.Configuration = AsyncOperationPoller.Configuration()
    ) async throws -> VideoData {
        let generationID = try await imageToVideoStart(
            image: image,
            cfgScale: cfgScale,
            motionBucketId: motionBucketId,
            seed: seed
        )
        
        let result = try await poller.poll(
            fetchOperation: { [weak self] in
                guard let self = self else {
                    throw StabilityError.unknown(message: "VideoAPI deallocated")
                }
                return try await self.imageToVideoFetch(generationID: generationID.id)
            },
            isComplete: { $0.isComplete },
            configuration: pollingConfiguration
        )
        
        guard let videoData = try result.toVideoData() else {
            throw StabilityError.invalidResponse(message: "No output video in completed result")
        }
        
        return VideoData(data: videoData, mimeType: "video/mp4")
    }
}
