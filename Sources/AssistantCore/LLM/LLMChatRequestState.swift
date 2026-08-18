//
//  LLMChatRequestState.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/15.
//


/// Chat 请求在 UI 中所处的阶段。
public enum LLMChatRequestState: Equatable, Sendable {
    case idle
    case sending
    case streaming
    case success
    case failure
    case cancel
}
