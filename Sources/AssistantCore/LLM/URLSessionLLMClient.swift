//
//  URLSessionLLMClient.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// 使用 URLSession 发送一次非 Streaming 的 JSON 请求。
///
/// Day 1 先把请求链路拆清楚；Streaming、重试、取消和 Provider 错误归一化在后续阶段加入。
public struct URLSessionLLMClient: LLMClient {
    private let endpoint: LLMEndpoint
    private let session: URLSession

    public init(endpoint: LLMEndpoint, session: URLSession = .shared) {
        self.endpoint = endpoint
        self.session = session
    }

    func makeURLRequest(for request: LLMRequest) throws -> URLRequest {
        var urlRequest = URLRequest(url: endpoint.url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(endpoint.apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        return urlRequest
    }

    public func send(_ request: LLMRequest) async throws -> LLMResponse {
        let urlRequest = try makeURLRequest(for: request)

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMClientError.invalidHTTPResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
            throw LLMClientError.httpError(statusCode: httpResponse.statusCode, body: body)
        }

        return try JSONDecoder().decode(LLMResponse.self, from: data)
    }
}
