import XCTest
@testable import StabilityAI

final class StabilityAITests: XCTestCase {
    var client: StabilityClient!
    var mockImageData: ImageData!
    
    override func setUp() {
        super.setUp()
        client = StabilityClient(apiKey: "test-key")
        mockImageData = ImageData(data: Data([0x89, 0x50, 0x4E, 0x47]), mimeType: "image/png")
    }
    
    // MARK: - Core Tests
    
    func testClientInitialization() {
        XCTAssertNotNil(client.v1)
        XCTAssertNotNil(client.v2Beta)
    }
    
    func testImageDataCreation() {
        let data = Data([0x89, 0x50, 0x4E, 0x47])
        let imageData = ImageData(data: data, mimeType: "image/png")
        XCTAssertEqual(imageData.data, data)
        XCTAssertEqual(imageData.mimeType, "image/png")
    }
    
    func testTextPromptCreation() {
        let prompt = TextPrompt(text: "A beautiful sunset", weight: 0.8)
        XCTAssertEqual(prompt.text, "A beautiful sunset")
        XCTAssertEqual(prompt.weight, 0.8)
    }
    
    func testAspectRatioValues() {
        XCTAssertEqual(AspectRatio.ratio16_9.rawValue, "16:9")
        XCTAssertEqual(AspectRatio.ratio1_1.rawValue, "1:1")
        XCTAssertEqual(AspectRatio.ratio9_16.rawValue, "9:16")
    }
    
    func testSamplerValues() {
        XCTAssertEqual(Sampler.kEuler.rawValue, "K_EULER")
        XCTAssertEqual(Sampler.ddim.rawValue, "DDIM")
        XCTAssertEqual(Sampler.kDpmpp2m.rawValue, "K_DPMPP_2M")
    }
    
    func testStylePresetValues() {
        XCTAssertEqual(StylePreset.anime.rawValue, "anime")
        XCTAssertEqual(StylePreset.digitalArt.rawValue, "digital-art")
        XCTAssertEqual(StylePreset.photographic.rawValue, "photographic")
    }
    
    func testOutputFormatValues() {
        XCTAssertEqual(OutputFormat.png.rawValue, "image/png")
        XCTAssertEqual(OutputFormat.jpeg.rawValue, "image/jpeg")
        XCTAssertEqual(OutputFormat.webp.rawValue, "image/webp")
    }
    
    func testFinishReasonValues() {
        XCTAssertEqual(FinishReason.success.rawValue, "SUCCESS")
        XCTAssertEqual(FinishReason.contentFiltered.rawValue, "CONTENT_FILTERED")
        XCTAssertEqual(FinishReason.error.rawValue, "ERROR")
    }
    
    func testMaskSourceValues() {
        XCTAssertEqual(MaskSource.maskImageWhite.rawValue, "MASK_IMAGE_WHITE")
        XCTAssertEqual(MaskSource.maskImageBlack.rawValue, "MASK_IMAGE_BLACK")
        XCTAssertEqual(MaskSource.initImageAlpha.rawValue, "INIT_IMAGE_ALPHA")
    }
    
    // MARK: - V1 Parameter Tests
    
    func testTextToImageParameters() {
        let params = TextToImageParameters(
            height: 1024,
            width: 1024,
            cfgScale: 7.0,
            sampler: .kEuler,
            samples: 1,
            seed: 42,
            steps: 30,
            stylePreset: .anime
        )
        XCTAssertEqual(params.height, 1024)
        XCTAssertEqual(params.width, 1024)
        XCTAssertEqual(params.cfgScale, 7.0)
        XCTAssertEqual(params.sampler, .kEuler)
        XCTAssertEqual(params.seed, 42)
    }
    
    func testImageToImageParameters() {
        let params = ImageToImageParameters(
            imageStrength: 0.5,
            initImageMode: .imageStrength,
            cfgScale: 7.0,
            steps: 30
        )
        XCTAssertEqual(params.imageStrength, 0.5)
        XCTAssertEqual(params.initImageMode, .imageStrength)
        XCTAssertEqual(params.cfgScale, 7.0)
    }
    
    // MARK: - V2Beta Generate Parameter Tests
    
    func testUltraParameters() {
        let params = UltraParameters(
            prompt: "Test prompt",
            negativePrompt: "Bad quality",
            aspectRatio: .ratio16_9,
            seed: 123,
            outputFormat: .png
        )
        XCTAssertEqual(params.prompt, "Test prompt")
        XCTAssertEqual(params.negativePrompt, "Bad quality")
        XCTAssertEqual(params.aspectRatio, .ratio16_9)
        XCTAssertEqual(params.seed, 123)
        XCTAssertEqual(params.outputFormat, .png)
    }
    
    func testCoreParameters() {
        let params = CoreParameters(
            prompt: "Test prompt",
            aspectRatio: .ratio1_1,
            stylePreset: .digitalArt
        )
        XCTAssertEqual(params.prompt, "Test prompt")
        XCTAssertEqual(params.aspectRatio, .ratio1_1)
        XCTAssertEqual(params.stylePreset, .digitalArt)
    }
    
    func testSD3TextToImageParameters() {
        let params = SD3TextToImageParameters(
            prompt: "Test prompt",
            aspectRatio: .ratio16_9,
            model: .sd3Large
        )
        XCTAssertEqual(params.prompt, "Test prompt")
        XCTAssertEqual(params.aspectRatio, .ratio16_9)
        XCTAssertEqual(params.model, .sd3Large)
    }
    
    func testSD3ImageToImageParameters() {
        let params = SD3ImageToImageParameters(
            image: mockImageData,
            prompt: "Transform this",
            strength: 0.7,
            model: .sd3Medium
        )
        XCTAssertEqual(params.prompt, "Transform this")
        XCTAssertEqual(params.strength, 0.7)
        XCTAssertEqual(params.model, .sd3Medium)
    }
    
    func testSD3ModelValues() {
        XCTAssertEqual(SD3Model.sd3Large.rawValue, "sd3-large")
        XCTAssertEqual(SD3Model.sd3LargeTurbo.rawValue, "sd3-large-turbo")
        XCTAssertEqual(SD3Model.sd3Medium.rawValue, "sd3-medium")
    }
    
    // MARK: - V2Beta Edit Parameter Tests
    
    func testEraseParameters() {
        let params = EraseParameters(
            image: mockImageData,
            mask: mockImageData,
            prompt: "Remove object",
            seed: 42
        )
        XCTAssertEqual(params.prompt, "Remove object")
        XCTAssertEqual(params.seed, 42)
        XCTAssertNotNil(params.mask)
    }
    
    func testInpaintParameters() {
        let params = InpaintParameters(
            image: mockImageData,
            prompt: "Add flowers",
            mask: mockImageData,
            negativePrompt: "Ugly",
            seed: 100
        )
        XCTAssertEqual(params.prompt, "Add flowers")
        XCTAssertEqual(params.negativePrompt, "Ugly")
        XCTAssertNotNil(params.mask)
    }
    
    func testOutpaintParameters() {
        let params = OutpaintParameters(
            image: mockImageData,
            prompt: "Extend landscape",
            left: 100,
            right: 100,
            up: 50,
            down: 50
        )
        XCTAssertEqual(params.prompt, "Extend landscape")
        XCTAssertEqual(params.left, 100)
        XCTAssertEqual(params.right, 100)
        XCTAssertEqual(params.up, 50)
        XCTAssertEqual(params.down, 50)
    }
    
    func testSearchAndReplaceParameters() {
        let params = SearchAndReplaceParameters(
            image: mockImageData,
            prompt: "Red car",
            searchPrompt: "Blue car",
            seed: 42
        )
        XCTAssertEqual(params.prompt, "Red car")
        XCTAssertEqual(params.searchPrompt, "Blue car")
        XCTAssertEqual(params.seed, 42)
    }
    
    // MARK: - V2Beta Control Parameter Tests
    
    func testSketchParameters() {
        let params = SketchParameters(
            image: mockImageData,
            prompt: "Detailed drawing",
            controlStrength: 0.7,
            seed: 42
        )
        XCTAssertEqual(params.prompt, "Detailed drawing")
        XCTAssertEqual(params.controlStrength, 0.7)
        XCTAssertEqual(params.seed, 42)
    }
    
    func testStructureParameters() {
        let params = StructureParameters(
            image: mockImageData,
            prompt: "Modern building",
            controlStrength: 0.8,
            outputFormat: .png
        )
        XCTAssertEqual(params.prompt, "Modern building")
        XCTAssertEqual(params.controlStrength, 0.8)
        XCTAssertEqual(params.outputFormat, .png)
    }
    
    func testStyleParameters() {
        let params = StyleParameters(
            image: mockImageData,
            prompt: "Apply style",
            fidelity: 0.5,
            seed: 123
        )
        XCTAssertEqual(params.prompt, "Apply style")
        XCTAssertEqual(params.fidelity, 0.5)
        XCTAssertEqual(params.seed, 123)
    }
    
    // MARK: - Error Handling Tests
    
    func testStabilityErrorDescriptions() {
        let unauthorized = StabilityError.unauthorized(message: "Invalid key")
        XCTAssertTrue(unauthorized.localizedDescription.contains("Invalid key"))
        
        let badRequest = StabilityError.badRequest(message: "Bad params", details: nil)
        XCTAssertTrue(badRequest.localizedDescription.contains("Bad params"))
        
        let rateLimited = StabilityError.rateLimitExceeded(retryAfter: 10)
        XCTAssertTrue(rateLimited.localizedDescription.contains("10"))
        
        let serverError = StabilityError.serverError(message: "Server down", statusCode: 500)
        XCTAssertTrue(serverError.localizedDescription.contains("500"))
    }
    
    func testStabilityErrorRecoverySuggestions() {
        let unauthorized = StabilityError.unauthorized(message: "Invalid key")
        XCTAssertNotNil(unauthorized.recoverySuggestion)
        XCTAssertTrue(unauthorized.recoverySuggestion!.contains("API key"))
        
        let rateLimited = StabilityError.rateLimitExceeded(retryAfter: nil)
        XCTAssertNotNil(rateLimited.recoverySuggestion)
        XCTAssertTrue(rateLimited.recoverySuggestion!.contains("Wait"))
    }
    
    // MARK: - Async Operation Poller Tests
    
    func testAsyncOperationPollerConfiguration() {
        let config = AsyncOperationPoller.Configuration(
            pollInterval: 5.0,
            timeout: 300.0
        )
        XCTAssertEqual(config.pollInterval, 5.0)
        XCTAssertEqual(config.timeout, 300.0)
    }
    
    func testAsyncOperationPollerDefaultConfiguration() {
        let config = AsyncOperationPoller.Configuration()
        XCTAssertEqual(config.pollInterval, 10.0)
        XCTAssertEqual(config.timeout, 300.0)
    }
    
    // MARK: - Response Model Tests
    
    func testArtifactDecoding() throws {
        let json = """
        {
            "base64": "iVBORw0KGgo=",
            "seed": 12345,
            "finishReason": "SUCCESS"
        }
        """
        let data = json.data(using: .utf8)!
        let artifact = try JSONDecoder().decode(Artifact.self, from: data)
        
        XCTAssertEqual(artifact.base64, "iVBORw0KGgo=")
        XCTAssertEqual(artifact.seed, 12345)
        XCTAssertEqual(artifact.finishReason, .success)
    }
    
    func testUpscaleResultIsComplete() throws {
        let completeJSON = """
        {
            "id": "test-id",
            "status": "complete",
            "output": "base64data"
        }
        """
        let completeData = completeJSON.data(using: .utf8)!
        let completeResult = try JSONDecoder().decode(UpscaleResult.self, from: completeData)
        XCTAssertTrue(completeResult.isComplete)
        
        let pendingJSON = """
        {
            "id": "test-id",
            "status": "pending",
            "output": null
        }
        """
        let pendingData = pendingJSON.data(using: .utf8)!
        let pendingResult = try JSONDecoder().decode(UpscaleResult.self, from: pendingData)
        XCTAssertFalse(pendingResult.isComplete)
    }
    
    func testVideoResultIsComplete() throws {
        let completeJSON = """
        {
            "id": "video-id",
            "status": "complete",
            "video": "base64videodata"
        }
        """
        let data = completeJSON.data(using: .utf8)!
        let result = try JSONDecoder().decode(VideoResult.self, from: data)
        XCTAssertTrue(result.isComplete)
        XCTAssertNotNil(result.video)
    }
    
    // MARK: - Multipart Form Data Tests
    
    func testMultipartFormDataTextField() {
        var formData = MultipartFormData()
        formData.addTextField(named: "prompt", value: "Test prompt")
        let data = formData.finalize()
        
        let string = String(data: data, encoding: .utf8)!
        XCTAssertTrue(string.contains("name=\"prompt\""))
        XCTAssertTrue(string.contains("Test prompt"))
    }
    
    func testMultipartFormDataFileField() {
        var formData = MultipartFormData()
        let imageData = Data([0x89, 0x50, 0x4E, 0x47])
        formData.addFileField(named: "image", data: imageData, mimeType: "image/png")
        let data = formData.finalize()
        
        // Check that data is not empty and contains expected size
        XCTAssertGreaterThan(data.count, imageData.count)
        
        // Convert parts that should be text
        if let string = String(data: data, encoding: .utf8) {
            XCTAssertTrue(string.contains("name=\"image\"") || string.contains("image/png"))
        }
    }
    
    func testMultipartFormDataContentType() {
        let formData = MultipartFormData()
        XCTAssertTrue(formData.contentType.starts(with: "multipart/form-data; boundary="))
    }
    
    // MARK: - Model Encoding Tests
    
    func testTextPromptEncoding() throws {
        let prompt = TextPrompt(text: "Test", weight: 0.5)
        let encoder = JSONEncoder()
        let data = try encoder.encode(prompt)
        let json = String(data: data, encoding: .utf8)!
        
        XCTAssertTrue(json.contains("Test"))
        XCTAssertTrue(json.contains("0.5"))
    }
    
    func testAccountDecoding() throws {
        let json = """
        {
            "email": "test@example.com",
            "id": "user-123",
            "organizations": [],
            "profile_picture": "https://example.com/pic.png"
        }
        """
        let data = json.data(using: .utf8)!
        let account = try JSONDecoder().decode(Account.self, from: data)
        
        XCTAssertEqual(account.email, "test@example.com")
        XCTAssertEqual(account.id, "user-123")
        XCTAssertEqual(account.profilePicture, "https://example.com/pic.png")
    }
    
    func testBalanceDecoding() throws {
        let json = """
        {
            "credits": 42.5
        }
        """
        let data = json.data(using: .utf8)!
        let balance = try JSONDecoder().decode(Balance.self, from: data)
        
        XCTAssertEqual(balance.credits, 42.5)
    }
    
    func testEngineDecoding() throws {
        let json = """
        {
            "id": "stable-diffusion-xl-1024-v1-0",
            "name": "Stable Diffusion XL",
            "description": "SDXL model",
            "type": "PICTURE"
        }
        """
        let data = json.data(using: .utf8)!
        let engine = try JSONDecoder().decode(Engine.self, from: data)
        
        XCTAssertEqual(engine.id, "stable-diffusion-xl-1024-v1-0")
        XCTAssertEqual(engine.name, "Stable Diffusion XL")
        XCTAssertEqual(engine.type, "PICTURE")
    }
}
