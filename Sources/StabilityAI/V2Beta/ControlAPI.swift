import Foundation

/// Parameters for sketch-based generation
public struct SketchParameters {
    public var image: ImageData
    public var prompt: String
    public var negativePrompt: String?
    public var controlStrength: Double?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String,
        negativePrompt: String? = nil,
        controlStrength: Double? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.controlStrength = controlStrength
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for structure-based generation
public struct StructureParameters {
    public var image: ImageData
    public var prompt: String
    public var negativePrompt: String?
    public var controlStrength: Double?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String,
        negativePrompt: String? = nil,
        controlStrength: Double? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.controlStrength = controlStrength
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Parameters for style-based generation
public struct StyleParameters {
    public var image: ImageData
    public var prompt: String
    public var negativePrompt: String?
    public var fidelity: Double?
    public var seed: UInt32?
    public var outputFormat: OutputFormat?
    
    public init(
        image: ImageData,
        prompt: String,
        negativePrompt: String? = nil,
        fidelity: Double? = nil,
        seed: UInt32? = nil,
        outputFormat: OutputFormat? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.negativePrompt = negativePrompt
        self.fidelity = fidelity
        self.seed = seed
        self.outputFormat = outputFormat
    }
}

/// Control API operations
public final class ControlAPI {
    private let networkManager: NetworkManager
    private let baseURL: String
    
    init(networkManager: NetworkManager, baseURL: String) {
        self.networkManager = networkManager
        self.baseURL = baseURL
    }
    
    /// Generate image from sketch
    /// - Parameter parameters: Sketch parameters
    /// - Returns: Generated image data
    public func sketch(parameters: SketchParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/control/sketch") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let controlStrength = parameters.controlStrength {
            formData.addTextField(named: "control_strength", value: "\(controlStrength)")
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
    
    /// Generate image from structure
    /// - Parameter parameters: Structure parameters
    /// - Returns: Generated image data
    public func structure(parameters: StructureParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/control/structure") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let controlStrength = parameters.controlStrength {
            formData.addTextField(named: "control_strength", value: "\(controlStrength)")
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
    
    /// Generate image with style transfer
    /// - Parameter parameters: Style parameters
    /// - Returns: Generated image data
    public func style(parameters: StyleParameters) async throws -> ImageData {
        guard let url = URL(string: "\(baseURL)/stable-image/control/style") else {
            throw StabilityError.invalidResponse(message: "Invalid URL")
        }
        
        var formData = MultipartFormData()
        formData.addFileField(named: "image", data: parameters.image.data, mimeType: parameters.image.mimeType)
        formData.addTextField(named: "prompt", value: parameters.prompt)
        
        if let negativePrompt = parameters.negativePrompt {
            formData.addTextField(named: "negative_prompt", value: negativePrompt)
        }
        if let fidelity = parameters.fidelity {
            formData.addTextField(named: "fidelity", value: "\(fidelity)")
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
}
