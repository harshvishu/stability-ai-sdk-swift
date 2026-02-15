import Foundation

/// Errors that can occur when interacting with the Stability AI API
public enum StabilityError: Error, LocalizedError {
    /// Invalid API key or authentication failed
    case unauthorized(message: String)
    
    /// Request parameters are invalid
    case badRequest(message: String, details: [String: Any]?)
    
    /// Requested resource not found
    case notFound(message: String)
    
    /// Permission denied for the requested operation
    case permissionDenied(message: String)
    
    /// Rate limit exceeded (150 requests per 10 seconds)
    case rateLimitExceeded(retryAfter: TimeInterval?)
    
    /// Server error occurred
    case serverError(message: String, statusCode: Int)
    
    /// Network error occurred
    case networkError(Error)
    
    /// Invalid response from server
    case invalidResponse(message: String)
    
    /// Decoding error
    case decodingError(Error)
    
    /// Invalid image data
    case invalidImageData(message: String)
    
    /// Operation timeout
    case timeout(message: String)
    
    /// Unknown error
    case unknown(message: String)
    
    public var errorDescription: String? {
        switch self {
        case .unauthorized(let message):
            return "Unauthorized: \(message)"
        case .badRequest(let message, _):
            return "Bad Request: \(message)"
        case .notFound(let message):
            return "Not Found: \(message)"
        case .permissionDenied(let message):
            return "Permission Denied: \(message)"
        case .rateLimitExceeded(let retryAfter):
            if let retry = retryAfter {
                return "Rate limit exceeded. Retry after \(retry) seconds"
            }
            return "Rate limit exceeded (150 requests per 10 seconds)"
        case .serverError(let message, let code):
            return "Server Error (\(code)): \(message)"
        case .networkError(let error):
            return "Network Error: \(error.localizedDescription)"
        case .invalidResponse(let message):
            return "Invalid Response: \(message)"
        case .decodingError(let error):
            return "Decoding Error: \(error.localizedDescription)"
        case .invalidImageData(let message):
            return "Invalid Image Data: \(message)"
        case .timeout(let message):
            return "Timeout: \(message)"
        case .unknown(let message):
            return "Unknown Error: \(message)"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .unauthorized:
            return "Check your API key at https://platform.stability.ai/account/keys"
        case .badRequest(_, let details):
            if let details = details {
                return "Review request parameters: \(details)"
            }
            return "Review your request parameters"
        case .rateLimitExceeded:
            return "Wait before making additional requests or upgrade your plan"
        case .networkError:
            return "Check your internet connection and try again"
        case .serverError:
            return "Try again later or contact support at https://platform.stability.ai/support"
        default:
            return nil
        }
    }
}
