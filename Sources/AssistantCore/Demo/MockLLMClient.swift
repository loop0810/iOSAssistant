import Foundation

/// 用来在没有真实 Provider 时模拟 LLM 行为的客户端。
///
/// 它不访问网络，只按照 `behavior` 返回固定响应或抛出固定错误。
public actor MockLLMClient: LLMClient {
    public enum MockError: Error, Equatable, LocalizedError, Sendable {
        case simulatedFailure

        public var errorDescription: String? {
            switch self {
            case .simulatedFailure:
                return "这是一次模拟的 LLM 请求失败。"
            }
        }
    }

    public enum Behavior: Sendable {
        case success(LLMResponse)
        case failure(MockError)
    }

    public static let defaultResponse = LLMResponse(
        id: "mock-response-1",
        model: "mock-model",
        choices: [
            LLMResponse.Choice(
                index: 0,
                message: LLMMessage(
                    role: .assistant,
                    content: "这是来自 Mock LLM 的回答。它没有访问网络，只是返回预先配置的结果。"
                ),
                finishReason: "stop"
            )
        ]
    )

    private var behavior: Behavior
    private let delay: Duration
    public private(set) var requestCount = 0

    public init(
        behavior: Behavior = .success(MockLLMClient.defaultResponse),
        delay: Duration = .milliseconds(450)
    ) {
        self.behavior = behavior
        self.delay = delay
    }

    public func setBehavior(_ behavior: Behavior) {
        self.behavior = behavior
    }

    public func send(_ request: LLMRequest) async throws -> LLMResponse {
        requestCount += 1

        try await Task.sleep(for: delay)
        try Task.checkCancellation()

        switch behavior {
        case let .success(response):
            return response
        case let .failure(error):
            throw error
        }
    }
}
