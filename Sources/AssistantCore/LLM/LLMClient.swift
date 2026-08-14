//
//  LLMClient.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

public protocol LLMClient: Sendable {
    func send(_ request: LLMRequest) async throws -> LLMResponse
}

public struct LLMEndpoint: Sendable {
    public let url: URL
    public let apiKey: String

    public init(url: URL, apiKey: String) {
        self.url = url
        self.apiKey = apiKey
    }
}

public enum LLMClientError: Error, Equatable, LocalizedError {
    case invalidHTTPResponse
    case httpError(statusCode: Int, body: String)
    case emptyChoices

    public var errorDescription: String? {
        switch self {
        case .invalidHTTPResponse:
            return "响应不是有效的 HTTP 响应。"
        case let .httpError(statusCode, body):
            return "LLM 请求失败（HTTP \(statusCode)）：\(body)"
        case .emptyChoices:
            return "LLM 响应没有可用的 choices。"
        }
    }
}

