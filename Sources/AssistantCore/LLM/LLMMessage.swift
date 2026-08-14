//
//  LLMMessage.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

/// 一条发送给模型的上下文消息。
public struct LLMMessage: Codable, Equatable, Sendable {
    public enum Role: String, Codable, Sendable {
        case system
        case user
        case assistant
        case tool
    }

    public let role: Role
    public let content: String?
    public let toolCalls: [LLMToolCall]?
    public let toolCallID: String?

    public init(
        role: Role,
        content: String? = nil,
        toolCalls: [LLMToolCall]? = nil,
        toolCallID: String? = nil
    ) {
        self.role = role
        self.content = content
        self.toolCalls = toolCalls
        self.toolCallID = toolCallID
    }

    private enum CodingKeys: String, CodingKey {
        case role
        case content
        case toolCalls = "tool_calls"
        case toolCallID = "tool_call_id"
    }
}
