import XCTest
@testable import AssistantCore

final class LLMRequestTests: XCTestCase {
    func testRequestEncodesTheMinimumConversationShape() throws {
        let request = DayOneRequestFactory.makeRequest(
            userText: "什么是 Context Window?",
            model: "demo-model"
        )

        let data = try JSONEncoder().encode(request)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )

        XCTAssertEqual(json["model"] as? String, "demo-model")
        XCTAssertEqual(json["stream"] as? Bool, false)
        XCTAssertNotNil(json["temperature"] as? NSNumber)

        let messages = try XCTUnwrap(json["messages"] as? [[String: Any]])
        XCTAssertEqual(messages.count, 2)
        XCTAssertEqual(messages[0]["role"] as? String, "system")
        XCTAssertEqual(messages[1]["role"] as? String, "user")
        XCTAssertEqual(messages[1]["content"] as? String, "什么是 Context Window?")
    }

    func testResponseDecodesProviderStyleChoice() throws {
        let data = Data(
            """
            {
              "id": "response-1",
              "model": "demo-model",
              "choices": [
                {
                  "index": 0,
                  "message": {"role": "assistant", "content": "这是一个回答。"},
                  "finish_reason": "stop"
                }
              ]
            }
            """.utf8
        )

        let response = try JSONDecoder().decode(LLMResponse.self, from: data)
        XCTAssertEqual(response.id, "response-1")
        XCTAssertEqual(response.choices.first?.message.role, .assistant)
        XCTAssertEqual(response.choices.first?.message.content, "这是一个回答。")
        XCTAssertEqual(response.choices.first?.finishReason, "stop")
    }

    func testURLSessionClientBuildsAuthenticatedPostRequest() throws {
        let endpoint = LLMEndpoint(
            url: try XCTUnwrap(URL(string: "https://example.com/v1/chat/completions")),
            apiKey: "test-key"
        )
        let client = URLSessionLLMClient(endpoint: endpoint)
        let request = DayOneRequestFactory.makeRequest(
            userText: "请求体里有什么？",
            model: "demo-model"
        )

        let urlRequest = try client.makeURLRequest(for: request)

        XCTAssertEqual(urlRequest.httpMethod, "POST")
        XCTAssertEqual(urlRequest.value(forHTTPHeaderField: "Content-Type"), "application/json")
        XCTAssertEqual(urlRequest.value(forHTTPHeaderField: "Authorization"), "Bearer test-key")

        let body = try XCTUnwrap(urlRequest.httpBody)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(json["model"] as? String, "demo-model")
    }
}
