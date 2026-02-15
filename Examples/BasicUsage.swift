import Foundation
import StabilityAI

/// Example demonstrating basic usage of the StabilityAI SDK
@main
struct StabilityAIExample {
    static func main() async throws {
        // Initialize client with your API key
        // Get your API key from: https://platform.stability.ai/account/keys
        guard let apiKey = ProcessInfo.processInfo.environment["STABILITY_API_KEY"] else {
            print("Error: STABILITY_API_KEY environment variable not set")
            print("Set it with: export STABILITY_API_KEY='your-api-key'")
            return
        }
        
        let client = StabilityClient(apiKey: apiKey)
        
        print("StabilityAI SDK Example")
        print("======================\n")
        
        // Example 1: Get account information
        print("1. Fetching account information...")
        do {
            let account = try await client.v1.user.getAccount()
            print("   ✓ Email: \(account.email)")
            print("   ✓ User ID: \(account.id)")
            
            let balance = try await client.v1.user.getBalance()
            print("   ✓ Credits: \(balance.credits)\n")
        } catch {
            print("   ✗ Error: \(error)\n")
        }
        
        // Example 2: List available engines
        print("2. Listing available engines...")
        do {
            let engines = try await client.v1.engines.listEngines()
            print("   ✓ Found \(engines.count) engines:")
            for engine in engines.prefix(3) {
                print("     - \(engine.name) (\(engine.id))")
            }
            print()
        } catch {
            print("   ✗ Error: \(error)\n")
        }
        
        // Example 3: Generate image with Stable Image Ultra
        print("3. Generating image with Stable Image Ultra...")
        do {
            let image = try await client.v2Beta.generate.ultra(
                parameters: UltraParameters(
                    prompt: "A serene mountain landscape at sunset with vibrant colors",
                    aspectRatio: .ratio16_9,
                    seed: 42
                )
            )
            print("   ✓ Image generated successfully!")
            print("   ✓ Size: \(image.data.count) bytes")
            print("   ✓ MIME type: \(image.mimeType)\n")
            
            // Save to file
            let outputURL = URL(fileURLWithPath: "output_ultra.png")
            try image.data.write(to: outputURL)
            print("   ✓ Saved to: \(outputURL.path)\n")
        } catch {
            print("   ✗ Error: \(error)\n")
        }
        
        // Example 4: Generate image with Stable Image Core
        print("4. Generating image with Stable Image Core...")
        do {
            let image = try await client.v2Beta.generate.core(
                parameters: CoreParameters(
                    prompt: "Abstract geometric patterns in vibrant colors",
                    stylePreset: .digitalArt,
                    aspectRatio: .ratio1_1
                )
            )
            print("   ✓ Image generated successfully!")
            print("   ✓ Size: \(image.data.count) bytes\n")
            
            // Save to file
            let outputURL = URL(fileURLWithPath: "output_core.png")
            try image.data.write(to: outputURL)
            print("   ✓ Saved to: \(outputURL.path)\n")
        } catch {
            print("   ✗ Error: \(error)\n")
        }
        
        // Example 5: Error handling demonstration
        print("5. Demonstrating error handling...")
        do {
            // This will fail with an invalid prompt
            _ = try await client.v2Beta.generate.ultra(
                parameters: UltraParameters(prompt: "")
            )
        } catch let error as StabilityError {
            print("   ✓ Caught StabilityError:")
            print("     - Description: \(error.localizedDescription)")
            if let suggestion = error.recoverySuggestion {
                print("     - Suggestion: \(suggestion)")
            }
            print()
        } catch {
            print("   ✗ Unexpected error: \(error)\n")
        }
        
        print("Example completed!")
    }
}
