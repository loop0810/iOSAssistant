import Foundation
import XCTest
@testable import AssistantCore

final class LLMProtocolTests: XCTestCase {
    func testJSONValueRoundTripsNestedJSON() throws {
        let value: LLMJSONValue = .object([
            "type": .string("object"),
            "active": .bool(true),
            "threshold": .number(0.75),
            "required": .array([.string("city")]),
            "properties": .object([
                "city": .object([
                    "type": .string("string")
                ])
            ])
        ])

        let data = try JSONEncoder().encode(value)
        let decoded = try JSONDecoder().decode(LLMJSONValue.self, from: data)

        XCTAssertEqual(decoded, value)
    }

    func testPlainRequestOmitsOptionalCapabilities() throws {
        let request = DayOneRequestFactory.makeRequest(
            userText: "普通文本",
            model: "demo-model"
        )

        let data = try JSONEncoder().encode(request)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )

        XCTAssertNil(json["response_format"])
        XCTAssertNil(json["tools"])
    }

    func testStructuredOutputAndToolDefinitionsEncodeProviderShape() throws {
        let taskSchema: LLMJSONValue = .object([
            "type": .string("object"),
            "properties": .object([
                "title": .object(["type": .string("string")])
            ]),
            "required": .array([.string("title")]),
            "additionalProperties": .bool(false)
        ])

        let responseFormat = LLMResponseFormat(
            jsonSchema: LLMJSONSchema(
                name: "task_result",
                schema: taskSchema
            )
        )

        let toolParameters: LLMJSONValue = .object([
            "type": .string("object"),
            "properties": .object([
                "city": .object(["type": .string("string")])
            ]),
            "required": .array([.string("city")]),
            "additionalProperties": .bool(false)
        ])

        let tool = LLMToolDefinition(
            type: "function",
            function: LLMTool(
                name: "get_weather",
                description: "查询指定城市的天气",
                parameters: toolParameters
            )
        )

        let request = LLMRequest(
            model: "demo-model",
            messages: [LLMMessage(role: .user, content: "查询天气")],
            responseFormat: responseFormat,
            tools: [tool]
        )

        let data = try JSONEncoder().encode(request)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data) as? [String: Any]
        )

        let responseFormatJSON = try XCTUnwrap(
            json["response_format"] as? [String: Any]
        )
        XCTAssertEqual(responseFormatJSON["type"] as? String, "json_schema")

        let jsonSchema = try XCTUnwrap(
            responseFormatJSON["json_schema"] as? [String: Any]
        )
        XCTAssertEqual(jsonSchema["name"] as? String, "task_result")
        XCTAssertEqual(jsonSchema["strict"] as? Bool, true)

        let tools = try XCTUnwrap(json["tools"] as? [[String: Any]])
        XCTAssertEqual(tools.count, 1)
        XCTAssertEqual(tools[0]["type"] as? String, "function")

        let function = try XCTUnwrap(tools[0]["function"] as? [String: Any])
        XCTAssertEqual(function["name"] as? String, "get_weather")
        XCTAssertEqual(function["description"] as? String, "查询指定城市的天气")
        XCTAssertNotNil(function["parameters"] as? [String: Any])
    }

    func testToolCallResponseDecodesAndToolResultEncodes() throws {
        let responseJSON = """
        {
          "id": "response-1",
          "model": "demo-model",
          "choices": [
            {
              "index": 0,
              "message": {
                "role": "assistant",
                "content": null,
                "tool_calls": [
                  {
                    "id": "call-1",
                    "type": "function",
                    "function": {
                      "name": "get_weather",
                      "arguments": "{\\"city\\":\\"Shanghai\\"}"
                    }
                  }
                ]
              },
              "finish_reason": "tool_calls"
            }
          ]
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(LLMResponse.self, from: responseJSON)
        let toolCall = try XCTUnwrap(response.choices.first?.message.toolCalls?.first)
        XCTAssertEqual(toolCall.id, "call-1")
        XCTAssertEqual(toolCall.function.name, "get_weather")
        XCTAssertEqual(toolCall.function.arguments, "{\"city\":\"Shanghai\"}")

        let toolResult = LLMMessage(
            role: .tool,
            content: "{\"temperature\": 27}",
            toolCallID: "call-1"
        )
        let encoded = try JSONEncoder().encode(toolResult)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        XCTAssertEqual(json["role"] as? String, "tool")
        XCTAssertEqual(json["tool_call_id"] as? String, "call-1")
        XCTAssertEqual(json["content"] as? String, "{\"temperature\": 27}")
    }
}
