import Foundation

/// Parameters for erase operation
public struct EraseParameters {
    public var image: ImageData
    public var mask: ImageData?
    public var prompt: String?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        mask: ImageData? = nil,
        prompt: String? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.mask = mask
        self.prompt = prompt
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for inpaint operation
public struct InpaintParameters {
    public var image: ImageData
    public var prompt: String
    public var mask: ImageData?
    public var negativePrompt: String?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String,
        mask: ImageData? = nil,
        negativePrompt: String? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.mask = mask
        self.negativePrompt = negativePrompt
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for outpaint operation
public struct OutpaintParameters {
    public var image: ImageData
    public var prompt: String?
    public var left: Int?
    public var right: Int?
    public var up: Int?
    public var down: Int?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String? = nil,
        left: Int? = nil,
        right: Int? = nil,
        up: Int? = nil,
        down: Int? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.left = left
        self.right = right
        self.up = up
        self.down = down
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for search and replace operation
public struct SearchAndReplaceParameters {
    public var image: ImageData
    public var prompt: String
    public var searchPrompt: String
    public var negativePrompt: String?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String,
        searchPrompt: String,
        negativePrompt: String? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.searchPrompt = searchPrompt
        self.negativePrompt = negativePrompt
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Edit API operations
public final class EditAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Erase parts of an image
    /// - Parameter parameters: Erase parameters
    /// - Returns: Edited image data
    public func erase(parameters: EraseParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/edit/erase") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        
        if let mask = parameters.mask {
            formData.addFileField(named: "mask", data: mask.data, mimeType: mask.mimeType)
        }
        if let prompt = parameters.prompt {
            formData.addTextField(named: "prompt", value: prompt)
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
    
    /// Inpaint parts of an image
    /// - Parameter parameters: Inpaint parameters
    /// - Returns: Edited image data
    public func inpaint(parameters: InpaintParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/edit/inpaint") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let mask = parameters.mask {
            formData.addFileField(named: "mask", data: mask.data, mimeType: mask.mimeType)
        }
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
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
    
    /// Outpaint to extend image boundaries
    /// - Parameter parameters: Outpaint parameters
    /// - Returns: Extended image data
    public func outpaint(parameters: OutpaintParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/edit/outpaint") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        
        if let prompt = parameters.prompt {
            formData.addTextField(named: "prompt", value: prompt)
        }
        if let left = parameters.left {
            formData.addTextField(named: "left", value: "\(left)")
        }
        if let right = parameters.right {
            formData.addTextField(named: "right", value: "\(right)")
        }
        if let up = parameters.up {
            formData.addTextField(named: "up", value: "\(up)")
        }
        if let down = parameters.down {
            formData.addTextField(named: "down", value: "\(down)")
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
    
    /// Search and replace objects in an image
    /// - Parameter parameters: Search and replace parameters
    /// - Returns: Edited image data
    public func searchAndReplace(parameters: SearchAndReplaceParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/edit/search-and-replace") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        formData.addTextField(named: "prompt", value: parameters.prompt)
        formData.addTextField(named: "search_prompt", value: parameters.searchPrompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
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
    
    /// Remove background from an image
    /// - Parameters:
    ///   - image: Image to process
    ///   - outputFormat: Output format
    /// - Returns: Image with background removed
    public func removeBackground(
        image: ImageData,
        outputFormat: OutputFormat? = nil
    ) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/edit/remove-background") else {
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
}
