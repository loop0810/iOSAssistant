import Foundation

public enum DayOneRequestFactory {
    public static func makeRequest(
        userText: String,
        model: String = "replace-with-model-name"
    ) -> LLMRequest {
        LLMRequest(
            model: model,
            messages: [
                LLMMessage(
                    role: .system,
                    content: "你是一个简洁、准确的 iOS 开发学习助手。"
                ),
                LLMMessage(role: .user, content: userText)
            ],
            temperature: 0.2,
            stream: false
        )
    }
}

