//
//  LLMRequest.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

/// Day 1 使用的最小 Chat Completions 风格请求。
///
/// 它只描述应用层需要表达的意图，不携带任何具体 Provider 的 SDK 类型。

public struct LLMRequest: Codable, Equatable, Sendable {
    public let model: String
    public let messages: [LLMMessage]
    public let temperature: Double?
    public let stream: Bool
    public let responseFormat: LLMResponseFormat?
    public let tools: [LLMToolDefinition]?

    public init(
        model: String,
        messages: [LLMMessage],
        temperature: Double? = nil,
        stream: Bool = false,
        responseFormat: LLMResponseFormat? = nil,
        tools: [LLMToolDefinition]? = nil
    ) {
        self.model = model
        self.messages = messages
        self.temperature = temperature
        self.stream = stream
        self.responseFormat = responseFormat
        self.tools = tools
    }

    private enum CodingKeys: String, CodingKey {
        case model
        case messages
        case temperature
        case stream
        case responseFormat = "response_format"
        case tools
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(model, forKey: .model)
        try container.encode(messages, forKey: .messages)
        try container.encodeIfPresent(temperature, forKey: .temperature)
        try container.encode(stream, forKey: .stream)
        try container.encodeIfPresent(responseFormat, forKey: .responseFormat)
        try container.encodeIfPresent(tools, forKey: .tools)
    }
}
