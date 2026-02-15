import Foundation

/// Utility for polling async operations until completion
public actor AsyncOperationPoller {
    /// Poll configuration
    public struct Configuration {
        /// Interval between polls in seconds
        public let pollInterval: TimeInterval
        
        /// Maximum time to wait before timing out
        public let timeout: TimeInterval
        
        public init(pollInterval: TimeInterval = 10.0, timeout: TimeInterval = 300.0) {
            self.pollInterval = pollInterval
            self.timeout = timeout
        }
    }
    
    /// Poll an async operation until completion
    /// - Parameters:
    ///   - fetchOperation: Async operation that fetches the current status
    ///   - isComplete: Closure that determines if the operation is complete
    ///   - configuration: Polling configuration
    /// - Returns: The completed result
    /// - Throws: StabilityError.timeout if operation doesn't complete within timeout
    func poll<T>(
        fetchOperation: @escaping () async throws -> T,
        isComplete: @escaping (T) -> Bool,
        configuration: Configuration = Configuration()
    ) async throws -> T {
        let startTime = Date()
        
        while true {
            let result = try await fetchOperation()
            
            if isComplete(result) {
                return result
            }
            
            let elapsed = Date().timeIntervalSince(startTime)
            if elapsed >= configuration.timeout {
                throw StabilityError.timeout(message: "Operation timed out after \(configuration.timeout) seconds")
            }
            
            try await Task.sleep(nanoseconds: UInt64(configuration.pollInterval * 1_000_000_000))
        }
    }
}
