import Foundation

/// Utility for building multipart/form-data requests
struct MultipartFormData {
    private var body = Data()
    private let boundary: String
    
    var contentType: String {
        "multipart/form-data; boundary=\(boundary)"
    }
    
    init(boundary: String = UUID().uuidString) {
        self.boundary = boundary
    }
    
    /// Add a text field
    mutating func addTextField(named name: String, value: String) {
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
        body.append("\(value)\r\n")
    }
    
    /// Add a file field
    mutating func addFileField(named name: String, data: Data, mimeType: String, filename: String = "image.png") {
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(name)\"; filename=\"\(filename)\"\r\n")
        body.append("Content-Type: \(mimeType)\r\n\r\n")
        body.append(data)
        body.append("\r\n")
    }
    
    /// Finalize the form data
    mutating func finalize() -> Data {
        body.append("--\(boundary)--\r\n")
        return body
    }
}

private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
