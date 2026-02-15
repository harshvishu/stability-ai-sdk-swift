import Foundation

/// Sampler algorithms for diffusion process
public enum Sampler: String, Codable {
    case ddim = "DDIM"
    case ddpm = "DDPM"
    case kDpmpp2m = "K_DPMPP_2M"
    case kDpmpp2sAncestral = "K_DPMPP_2S_ANCESTRAL"
    case kDpm2 = "K_DPM_2"
    case kDpm2Ancestral = "K_DPM_2_ANCESTRAL"
    case kEuler = "K_EULER"
    case kEulerAncestral = "K_EULER_ANCESTRAL"
    case kHeun = "K_HEUN"
    case kLms = "K_LMS"
}

/// Style presets for image generation
public enum StylePreset: String, Codable {
    case enhance
    case anime
    case photographic
    case digitalArt = "digital-art"
    case comicBook = "comic-book"
    case fantasyArt = "fantasy-art"
    case lineArt = "line-art"
    case analogFilm = "analog-film"
    case neonPunk = "neon-punk"
    case isometric
    case lowPoly = "low-poly"
    case origami
    case modelingCompound = "modeling-compound"
    case cinematic
    case threeDModel = "3d-model"
    case pixelArt = "pixel-art"
    case tileTexture = "tile-texture"
}

/// CLIP guidance preset options
public enum ClipGuidancePreset: String, Codable {
    case fastBlue = "FAST_BLUE"
    case fastGreen = "FAST_GREEN"
    case none = "NONE"
    case simple = "SIMPLE"
    case slow = "SLOW"
    case slower = "SLOWER"
    case slowest = "SLOWEST"
}

/// Aspect ratio options for image generation
public enum AspectRatio: String, Codable {
    case ratio1_1 = "1:1"
    case ratio16_9 = "16:9"
    case ratio21_9 = "21:9"
    case ratio2_3 = "2:3"
    case ratio3_2 = "3:2"
    case ratio4_5 = "4:5"
    case ratio5_4 = "5:4"
    case ratio9_16 = "9:16"
    case ratio9_21 = "9:21"
}

/// Text prompt with optional weight
public struct TextPrompt: Codable {
    /// The text prompt
    public let text: String
    
    /// Weight of the prompt (-1.0 to 1.0)
    public let weight: Double?
    
    /// Create a text prompt
    /// - Parameters:
    ///   - text: The prompt text
    ///   - weight: Optional weight (-1.0 to 1.0). Positive weights increase influence, negative weights decrease it
    public init(text: String, weight: Double? = nil) {
        self.text = text
        self.weight = weight
    }
}

/// Reason why image generation finished
public enum FinishReason: String, Codable {
    case success = "SUCCESS"
    case contentFiltered = "CONTENT_FILTERED"
    case error = "ERROR"
}

/// Mask source for inpainting operations
public enum MaskSource: String, Codable {
    case maskImageWhite = "MASK_IMAGE_WHITE"
    case maskImageBlack = "MASK_IMAGE_BLACK"
    case initImageAlpha = "INIT_IMAGE_ALPHA"
}

/// Init image mode for image-to-image operations
public enum InitImageMode: String, Codable {
    case imageStrength = "IMAGE_STRENGTH"
    case stepSchedule = "STEP_SCHEDULE"
}
