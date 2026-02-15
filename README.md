# StabilityAI Swift SDK

A comprehensive Swift SDK for [Stability.ai](https://stability.ai) REST APIs (v1 and v2beta) with support for iOS 15+, tvOS 15+, and macOS 12+.

## Features

- ✅ **Complete API Coverage**: Both v1 (legacy) and v2beta (current) endpoints
- ✅ **Modern Swift**: Async/await concurrency throughout
- ✅ **Type-Safe**: Strongly-typed enums and comprehensive error handling
- ✅ **Multi-Platform**: iOS, tvOS, and macOS support
- ✅ **Async Operations**: Built-in polling for long-running operations
- ✅ **Well-Documented**: Full Swift DocC documentation

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/stability-ai-sdk", from: "1.0.0")
]
```

Or add it via Xcode: File → Add Package Dependencies

## Quick Start

```swift
import StabilityAI

// Initialize the client with your API key
let client = StabilityClient(apiKey: "your-api-key")

// Generate an image using Stable Image Ultra
let image = try await client.v2Beta.generate.ultra(
    parameters: UltraParameters(
        prompt: "A serene mountain landscape at sunset",
        aspectRatio: .ratio16_9
    )
)

// Save the image (iOS/tvOS)
#if canImport(UIKit)
if let uiImage = image.toUIImage() {
    // Use the image
}
#endif
```

## API Reference

### V1 API (Legacy)

#### User Operations

```swift
// Get account information
let account = try await client.v1.user.getAccount()
print("Email: \(account.email)")

// Get credit balance
let balance = try await client.v1.user.getBalance()
print("Credits: \(balance.credits)")
```

#### Engine Operations

```swift
// List available engines
let engines = try await client.v1.engines.listEngines()
for engine in engines {
    print("\(engine.name): \(engine.description)")
}
```

#### Generation Operations

```swift
// Text-to-image
let response = try await client.v1.generation.textToImage(
    engineId: "stable-diffusion-xl-1024-v1-0",
    prompts: [TextPrompt(text: "A futuristic city", weight: 1.0)],
    parameters: TextToImageParameters(
        width: 1024,
        height: 1024,
        steps: 30,
        seed: 42
    )
)

// Convert artifacts to images
for artifact in response.artifacts {
    let imageData = try artifact.toImageData()
    // Use imageData
}

// Image-to-image
let result = try await client.v1.generation.imageToImage(
    engineId: "stable-diffusion-xl-1024-v1-0",
    initImage: inputImage,
    prompts: [TextPrompt(text: "Make it more vibrant")],
    parameters: ImageToImageParameters(imageStrength: 0.5)
)

// Upscale
let upscaled = try await client.v1.generation.upscale(
    engineId: "esrgan-v1-x2plus",
    image: inputImage
)

// Masking/Inpainting
let masked = try await client.v1.generation.masking(
    engineId: "stable-diffusion-xl-1024-v1-0",
    initImage: inputImage,
    maskSource: .maskImageWhite,
    maskImage: maskImage,
    prompts: [TextPrompt(text: "A red car")]
)
```

### V2Beta API (Current)

#### Generate Operations

```swift
// Stable Image Ultra (highest quality)
let ultraImage = try await client.v2Beta.generate.ultra(
    parameters: UltraParameters(
        prompt: "A majestic lion in the savanna",
        aspectRatio: .ratio16_9,
        seed: 12345
    )
)

// Stable Image Core (optimized for speed)
let coreImage = try await client.v2Beta.generate.core(
    parameters: CoreParameters(
        prompt: "Abstract geometric patterns",
        stylePreset: .digitalArt,
        aspectRatio: .ratio1_1
    )
)

// Stable Diffusion 3 - Text-to-Image
let sd3Image = try await client.v2Beta.generate.sd3TextToImage(
    parameters: SD3TextToImageParameters(
        prompt: "A cyberpunk street scene",
        model: .sd3Large,
        aspectRatio: .ratio16_9
    )
)

// Stable Diffusion 3 - Image-to-Image
let sd3Modified = try await client.v2Beta.generate.sd3ImageToImage(
    parameters: SD3ImageToImageParameters(
        image: inputImage,
        prompt: "Transform into watercolor painting",
        strength: 0.7
    )
)
```

#### Edit Operations

```swift
// Remove background
let noBg = try await client.v2Beta.edit.removeBackground(
    image: inputImage,
    outputFormat: .png
)

// Erase objects
let erased = try await client.v2Beta.edit.erase(
    parameters: EraseParameters(
        image: inputImage,
        mask: maskImage
    )
)

// Inpaint
let inpainted = try await client.v2Beta.edit.inpaint(
    parameters: InpaintParameters(
        image: inputImage,
        prompt: "A beautiful garden",
        mask: maskImage
    )
)

// Outpaint (extend image)
let extended = try await client.v2Beta.edit.outpaint(
    parameters: OutpaintParameters(
        image: inputImage,
        left: 100,
        right: 100,
        prompt: "Continue the landscape"
    )
)

// Search and replace
let replaced = try await client.v2Beta.edit.searchAndReplace(
    parameters: SearchAndReplaceParameters(
        image: inputImage,
        prompt: "A red sports car",
        searchPrompt: "blue sedan"
    )
)
```

#### Upscale Operations

```swift
// Conservative upscale (fast, synchronous)
let upscaled = try await client.v2Beta.upscale.conservative(
    image: inputImage
)

// Creative upscale (high quality, asynchronous with automatic polling)
let creativeUpscaled = try await client.v2Beta.upscale.creative(
    image: inputImage,
    prompt: "Enhance details and sharpness"
)

// Manual control over async upscale
let generationID = try await client.v2Beta.upscale.creativeStart(
    image: inputImage,
    prompt: "Enhance details"
)

// Poll manually
var result = try await client.v2Beta.upscale.creativeFetch(generationID: generationID.id)
while !result.isComplete {
    try await Task.sleep(nanoseconds: 10_000_000_000) // 10 seconds
    result = try await client.v2Beta.upscale.creativeFetch(generationID: generationID.id)
}

if let upscaledImage = try result.toImageData() {
    // Use upscaled image
}
```

#### Control Operations

```swift
// Sketch to image
let sketchResult = try await client.v2Beta.control.sketch(
    parameters: SketchParameters(
        image: sketchImage,
        prompt: "A detailed architectural drawing",
        controlStrength: 0.7
    )
)

// Structure-based generation
let structureResult = try await client.v2Beta.control.structure(
    parameters: StructureParameters(
        image: structureImage,
        prompt: "A modern building",
        controlStrength: 0.8
    )
)

// Style transfer
let styledImage = try await client.v2Beta.control.style(
    parameters: StyleParameters(
        image: styleReference,
        prompt: "Apply this artistic style",
        fidelity: 0.5
    )
)
```

#### 3D Operations

```swift
// Generate 3D model from image
let model3D = try await client.v2Beta.threeD.stableFast3D(
    image: inputImage,
    textureResolution: 1024,
    foregroundRatio: 0.85
)

// Save GLB file
try model3D.data.write(to: outputURL)
```

#### Video Operations

```swift
// Image-to-video with automatic polling
let video = try await client.v2Beta.video.imageToVideo(
    image: inputImage,
    cfgScale: 1.8,
    motionBucketId: 127
)

// Save video
try video.data.write(to: videoURL)

// Manual control over async video generation
let videoGenID = try await client.v2Beta.video.imageToVideoStart(
    image: inputImage
)

// Poll manually
var videoResult = try await client.v2Beta.video.imageToVideoFetch(generationID: videoGenID.id)
while !videoResult.isComplete {
    try await Task.sleep(nanoseconds: 10_000_000_000)
    videoResult = try await client.v2Beta.video.imageToVideoFetch(generationID: videoGenID.id)
}
```

## Error Handling

The SDK provides comprehensive error handling with detailed error types:

```swift
do {
    let image = try await client.v2Beta.generate.ultra(
        parameters: UltraParameters(prompt: "A sunset")
    )
} catch let error as StabilityError {
    switch error {
    case .unauthorized(let message):
        print("Auth error: \(message)")
        print("Suggestion: \(error.recoverySuggestion ?? "")")
        
    case .rateLimitExceeded(let retryAfter):
        print("Rate limited. Retry after: \(retryAfter ?? 0) seconds")
        
    case .badRequest(let message, let details):
        print("Bad request: \(message)")
        if let details = details {
            print("Details: \(details)")
        }
        
    case .serverError(let message, let statusCode):
        print("Server error (\(statusCode)): \(message)")
        
    default:
        print("Error: \(error.localizedDescription)")
    }
}
```

## Image Handling

The SDK provides cross-platform image handling:

```swift
// From UIImage (iOS/tvOS)
#if canImport(UIKit)
let imageData = ImageData(image: uiImage, format: .png)
#endif

// From NSImage (macOS)
#if canImport(AppKit)
let imageData = ImageData(image: nsImage, format: .png)
#endif

// From file
let imageData = ImageData(contentsOf: fileURL)

// From raw data
let imageData = ImageData(data: data, mimeType: "image/png")

// Convert back to platform image
#if canImport(UIKit)
let uiImage = imageData?.toUIImage()
#elseif canImport(AppKit)
let nsImage = imageData?.toNSImage()
#endif
```

## Async Operation Polling

For long-running operations, you can customize polling behavior:

```swift
let config = AsyncOperationPoller.Configuration(
    pollInterval: 5.0,  // Poll every 5 seconds
    timeout: 600.0      // Timeout after 10 minutes
)

let video = try await client.v2Beta.video.imageToVideo(
    image: inputImage,
    pollingConfiguration: config
)
```

## Rate Limiting

The API is rate-limited to 150 requests per 10 seconds. The SDK automatically handles rate limit errors and provides retry information.

## Requirements

- iOS 15.0+ / tvOS 15.0+ / macOS 12.0+
- Swift 5.9+
- Xcode 15.0+

## Getting an API Key

1. Create an account at [platform.stability.ai](https://platform.stability.ai)
2. Navigate to [API Keys](https://platform.stability.ai/account/keys)
3. Generate a new API key

⚠️ **Keep your API key secure!** Never commit it to version control or share it publicly.

## Documentation

Full API documentation is available at [platform.stability.ai/docs](https://platform.stability.ai/docs)

## License

This SDK is provided under the MIT License. See LICENSE file for details.

## Support

- [Platform Documentation](https://platform.stability.ai/docs)
- [Support Form](https://platform.stability.ai/support)
- [Discord Community](https://discord.com/channels/1002292111942635562/1042896447311454361)
- [Status Page](https://stabilityai.instatus.com/)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
