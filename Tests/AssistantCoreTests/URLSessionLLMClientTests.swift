//
//  URLSessionLLMClientTests.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/21.
//

import Foundation
import XCTest
@testable import AssistantCore

final class URLSessionLLMClientTests: XCTestCase {
    func testSendSendsAuthenticatedPostAndDecodesSuccessResponse() async throws {
        let endpoint = LLMEndpoint(
            url: try XCTUnwrap(URL(string: "https://example.com/v1/chat/completions")),
            apiKey: "test-key"
        )
        let request = DayOneRequestFactory.makeRequest(
            userText: "URLProtocol 测试",
            model: "demo-model"
        )

        let responseData = Data(
            """
            {
              "id": "response-1",
              "model": "demo-model",
              "choices": [
                {
                  "index": 0,
                  "message": {
                    "role": "assistant",
                    "content": "这是一次成功的 URLSession 响应。"
                  },
                  "finish_reason": "stop"
                }
              ]
            }
            """.utf8
        )

        URLProtocolStub.requestHandler = { request in
            XCTAssertEqual(request.url, endpoint.url)
            XCTAssertEqual(request.httpMethod, "POST")
            XCTAssertEqual(
                request.value(forHTTPHeaderField: "Content-Type"),
                "application/json"
            )
            XCTAssertEqual(
                request.value(forHTTPHeaderField: "Authorization"),
                "Bearer test-key"
            )

            let body = try XCTUnwrap(readHTTPBody(from: request))
            let json = try XCTUnwrap(
                JSONSerialization.jsonObject(with: body) as? [String: Any]
            )
            XCTAssertEqual(json["model"] as? String, "demo-model")
            XCTAssertEqual(json["stream"] as? Bool, false)

            let messages = try XCTUnwrap(json["messages"] as? [[String: Any]])
            XCTAssertEqual(messages.last?["content"] as? String, "URLProtocol 测试")

            let response = try XCTUnwrap(
                HTTPURLResponse(
                    url: endpoint.url,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )
            )
            return (response, responseData)
        }
        defer {
            URLProtocolStub.requestHandler = nil
        }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        let session = URLSession(configuration: configuration)
        let client = URLSessionLLMClient(endpoint: endpoint, session: session)

        let response = try await client.send(request)

        XCTAssertEqual(response.id, "response-1")
        XCTAssertEqual(response.model, "demo-model")
        XCTAssertEqual(
            response.choices.first?.message.content,
            "这是一次成功的 URLSession 响应。"
        )
    }

    func testSendThrowsHTTPErrorAndPreservesStatusCodeAndBody() async throws {
        let endpoint = try makeEndpoint()
        let request = DayOneRequestFactory.makeRequest(userText: "触发限流")
        let errorBody = "{\"error\":{\"message\":\"rate limit\"}}"

        URLProtocolStub.requestHandler = { request in
            let response = try XCTUnwrap(
                HTTPURLResponse(
                    url: endpoint.url,
                    statusCode: 429,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )
            )
            return (response, Data(errorBody.utf8))
        }
        defer {
            URLProtocolStub.requestHandler = nil
        }

        let client = makeClient(endpoint: endpoint)

        do {
            _ = try await client.send(request)
            XCTFail("非 2xx 响应应该抛出错误")
        } catch let error as LLMClientError {
            XCTAssertEqual(
                error,
                .httpError(statusCode: 429, body: errorBody)
            )
        } catch {
            XCTFail("抛出了意料之外的错误：\(error)")
        }
    }

    func testSendThrowsDecodingErrorForInvalidSuccessBody() async throws {
        let endpoint = try makeEndpoint()
        let request = DayOneRequestFactory.makeRequest(userText: "无效响应")
        let invalidBody = Data("{\"id\":\"response-1\",\"choices\":\"not-an-array\"}".utf8)

        URLProtocolStub.requestHandler = { request in
            let response = try XCTUnwrap(
                HTTPURLResponse(
                    url: endpoint.url,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )
            )
            return (response, invalidBody)
        }
        defer {
            URLProtocolStub.requestHandler = nil
        }

        let client = makeClient(endpoint: endpoint)

        do {
            _ = try await client.send(request)
            XCTFail("无效 JSON 响应应该抛出解码错误")
        } catch is DecodingError {
            // 200 只代表 HTTP 成功，不能掩盖协议解码失败。
        } catch {
            XCTFail("抛出了意料之外的错误：\(error)")
        }
    }

    private func makeEndpoint() throws -> LLMEndpoint {
        LLMEndpoint(
            url: try XCTUnwrap(URL(string: "https://example.com/v1/chat/completions")),
            apiKey: "test-key"
        )
    }

    private func makeClient(endpoint: LLMEndpoint) -> URLSessionLLMClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        let session = URLSession(configuration: configuration)
        return URLSessionLLMClient(endpoint: endpoint, session: session)
    }
}

private final class URLProtocolStub: URLProtocol {
    nonisolated(unsafe)
    static var requestHandler:
        ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.requestHandler else {
            client?.urlProtocol(
                self,
                didFailWithError: URLError(.resourceUnavailable)
            )
            return
        }

        do {
            let (response, data) = try handler(request)

            client?.urlProtocol(
                self,
                didReceive: response,
                cacheStoragePolicy: .notAllowed
            )
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

private func readHTTPBody(from request: URLRequest) -> Data? {
    if let httpBody = request.httpBody {
        return httpBody
    }

    guard let stream = request.httpBodyStream else {
        return nil
    }

    stream.open()
    defer {
        stream.close()
    }

    var data = Data()
    var buffer = [UInt8](repeating: 0, count: 1_024)

    while stream.hasBytesAvailable {
        let count = stream.read(&buffer, maxLength: buffer.count)
        guard count > 0 else {
            break
        }
        data.append(buffer, count: count)
    }

    return data
}
