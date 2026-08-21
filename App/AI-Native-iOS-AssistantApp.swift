import AssistantCore
import SwiftUI

@main
struct AINativeiOSAssistantApp: App {
    private let configuration: AppLLMConfiguration

    init() {
        guard let configuration = AppLLMConfiguration(environment: ProcessInfo.processInfo.environment) else {
            fatalError("缺少 LLM_ENDPOINT、LLM_API_KEY 或 LLM_MODEL")
        }
        self.configuration = configuration
    }

    var body: some Scene {
        WindowGroup {
            ContentView(client: URLSessionLLMClient(endpoint: configuration.endpoint), model: configuration.model)
        }
    }
}
