import Foundation

/// HTTP methods supported by the API
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
}

/// Network manager for handling HTTP requests to Stability AI API
actor NetworkManager {
    private let apiKey: String
    private let session: URLSession
    
    /// Initialize network manager with API key
    /// - Parameter apiKey: Stability AI API key
    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }
    
    /// Perform HTTP request
    /// - Parameters:
    ///   - url: Request URL
    ///   - method: HTTP method
    ///   - body: Request body data
    ///   - headers: Additional headers
    /// - Returns: Response data and HTTP response
    func request(
        url: URL,
        method: HTTPMethod,
        body: Data? = nil,
        headers: [String: String] = [:]
    ) async throws -> (Data, HTTPURLResponse) {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw StabilityError.invalidResponse(message: "Invalid response type")
            }
            
            try validateResponse(httpResponse, data: data)
            
            return (data, httpResponse)
        } catch let error as StabilityError {
            throw error
        } catch {
            throw StabilityError.networkError(error)
        }
    }
    
    /// Validate HTTP response and throw appropriate errors
    private func validateResponse(_ response: HTTPURLResponse, data: Data) throws {
        switch response.statusCode {
        case 200...299:
            return
        case 400:
            let message = parseErrorMessage(from: data) ?? "Bad request"
            let details = parseErrorDetails(from: data)
            throw StabilityError.badRequest(message: message, details: details)
        case 401:
            let message = parseErrorMessage(from: data) ?? "API key missing or invalid"
            throw StabilityError.unauthorized(message: message)
        case 403:
            let message = parseErrorMessage(from: data) ?? "Permission denied"
            throw StabilityError.permissionDenied(message: message)
        case 404:
            let message = parseErrorMessage(from: data) ?? "Resource not found"
            throw StabilityError.notFound(message: message)
        case 429:
            let retryAfter = response.value(forHTTPHeaderField: "Retry-After")
                .flatMap { TimeInterval($0) }
            throw StabilityError.rateLimitExceeded(retryAfter: retryAfter)
        case 500...599:
            let message = parseErrorMessage(from: data) ?? "Server error"
            throw StabilityError.serverError(message: message, statusCode: response.statusCode)
        default:
            throw StabilityError.unknown(message: "Unexpected status code: \(response.statusCode)")
        }
    }
    
    /// Parse error message from response data
    private func parseErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["message"] as? String ?? json["error"] as? String
    }
    
    /// Parse error details from response data
    private func parseErrorDetails(from data: Data) -> [String: Any]? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["details"] as? [String: Any]
    }
}
