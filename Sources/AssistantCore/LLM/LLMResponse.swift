//
//  LLMResponse.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

import Foundation

/**
 {
     "response_format": {
       "type": "json_schema",
       "json_schema": {
         "name": "task_result",
         "strict": true,
         "schema": {
           "type": "object",
           "properties": {
             "title": { "type": "string" }
           },
           "required": ["title"],
           "additionalProperties": false
         }
       }
     }
   }
 */


public struct LLMResponseFormat: Codable, Equatable, Sendable {
    public let type: String
    public let jsonSchema: LLMJSONSchema

    public init(type: String = "json_schema", jsonSchema: LLMJSONSchema) {
        self.type = type
        self.jsonSchema = jsonSchema
    }

    private enum CodingKeys: String, CodingKey {
        case type
        case jsonSchema = "json_schema"
    }
}

/// Provider 返回的最小文本响应模型。
public struct LLMResponse: Codable, Equatable, Sendable {
    public let id: String?
    public let model: String?
    public let choices: [Choice]

    public struct Choice: Codable, Equatable, Sendable {
        public let index: Int
        public let message: LLMMessage
        public let finishReason: String?

        public init(
            index: Int,
            message: LLMMessage,
            finishReason: String? = nil
        ) {
            self.index = index
            self.message = message
            self.finishReason = finishReason
        }

        private enum CodingKeys: String, CodingKey {
            case index
            case message
            case finishReason = "finish_reason"
        }
    }

    public init(id: String? = nil, model: String? = nil, choices: [Choice]) {
        self.id = id
        self.model = model
        self.choices = choices
    }
}
