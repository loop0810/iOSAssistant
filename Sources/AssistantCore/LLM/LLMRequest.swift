import Foundation

/// Day 1 使用的最小 Chat Completions 风格请求。
///
/// 它只描述应用层需要表达的意图，不携带任何具体 Provider 的 SDK 类型。
public struct LLMRequest: Codable, Equatable, Sendable {
    public let model: String
    public let messages: [LLMMessage]
    public let temperature: Double?
    public let stream: Bool

    public init(
        model: String,
        messages: [LLMMessage],
        temperature: Double? = nil,
        stream: Bool = false
    ) {
        self.model = model
        self.messages = messages
        self.temperature = temperature
        self.stream = stream
    }

    private enum CodingKeys: String, CodingKey {
        case model
        case messages
        case temperature
        case stream
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(model, forKey: .model)
        try container.encode(messages, forKey: .messages)
        try container.encodeIfPresent(temperature, forKey: .temperature)
        try container.encode(stream, forKey: .stream)
    }
}

