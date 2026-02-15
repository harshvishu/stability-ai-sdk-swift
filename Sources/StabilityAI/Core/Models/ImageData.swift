import Foundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Represents image data for input/output operations
public struct ImageData {
    public let data: Data
    public let mimeType: String
    
    /// Create ImageData from raw data
    /// - Parameters:
    ///   - data: Image data
    ///   - mimeType: MIME type (e.g., "image/png", "image/jpeg")
    public init(data: Data, mimeType: String = "image/png") {
        self.data = data
        self.mimeType = mimeType
    }
    
    #if canImport(UIKit)
    /// Create ImageData from UIImage
    /// - Parameters:
    ///   - image: UIImage to convert
    ///   - compressionQuality: JPEG compression quality (0.0-1.0), only used for JPEG
    public init?(image: UIImage, format: ImageFormat = .png, compressionQuality: CGFloat = 0.9) {
        switch format {
        case .png:
            guard let data = image.pngData() else { return nil }
            self.data = data
            self.mimeType = "image/png"
        case .jpeg:
            guard let data = image.jpegData(compressionQuality: compressionQuality) else { return nil }
            self.data = data
            self.mimeType = "image/jpeg"
        }
    }
    
    /// Convert to UIImage
    public func toUIImage() -> UIImage? {
        UIImage(data: data)
    }
    #elseif canImport(AppKit)
    /// Create ImageData from NSImage
    /// - Parameters:
    ///   - image: NSImage to convert
    ///   - format: Output format
    public init?(image: NSImage, format: ImageFormat = .png) {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }
        let bitmapRep = NSBitmapImageRep(cgImage: cgImage)
        
        switch format {
        case .png:
            guard let data = bitmapRep.representation(using: .png, properties: [:]) else { return nil }
            self.data = data
            self.mimeType = "image/png"
        case .jpeg:
            guard let data = bitmapRep.representation(using: .jpeg, properties: [:]) else { return nil }
            self.data = data
            self.mimeType = "image/jpeg"
        }
    }
    
    /// Convert to NSImage
    public func toNSImage() -> NSImage? {
        NSImage(data: data)
    }
    #endif
    
    /// Create ImageData from file URL
    /// - Parameter url: File URL
    public init?(contentsOf url: URL) {
        guard let data = try? Data(contentsOf: url) else { return nil }
        
        let mimeType: String
        switch url.pathExtension.lowercased() {
        case "png":
            mimeType = "image/png"
        case "jpg", "jpeg":
            mimeType = "image/jpeg"
        case "webp":
            mimeType = "image/webp"
        default:
            mimeType = "application/octet-stream"
        }
        
        self.data = data
        self.mimeType = mimeType
    }
}

/// Image format options
public enum ImageFormat {
    case png
    case jpeg
}

/// Output format for API responses
public enum OutputFormat: String, Codable {
    case png = "image/png"
    case jpeg = "image/jpeg"
    case webp = "image/webp"
}
