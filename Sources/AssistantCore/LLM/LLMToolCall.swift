//
//  LLMToolCall.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

public struct LLMToolCall: Codable, Equatable, Sendable {
    public let id: String
    public let type: String
    public let function: LLMToolCallFunction

    public init(id: String, type: String = "function", function: LLMToolCallFunction) {
        self.id = id
        self.type = type
        self.function = function
    }
}

public struct LLMToolCallFunction: Codable, Equatable, Sendable {
    public let name: String
    public let arguments: String

    public init(name: String, arguments: String) {
        self.name = name
        self.arguments = arguments
    }
}
