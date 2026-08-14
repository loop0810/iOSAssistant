//
//  LLMTool.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

/**
 {
     "tools": [
       {
         "type": "function",
         "function": {
           "name": "get_weather",
           "description": "查询指定城市的天气",
           "parameters": {
             "type": "object",
             "properties": {
               "city": { "type": "string" }
             },
             "required": ["city"],
             "additionalProperties": false
           }
         }
       }
     ]
   }
 */

public struct LLMTool: Codable, Equatable, Sendable {
    public let name: String
    public let description: String
    public let parameters: LLMJSONValue

    public init(name: String, description: String, parameters: LLMJSONValue) {
        self.name = name
        self.description = description
        self.parameters = parameters
    }
}

public struct LLMToolDefinition: Codable, Equatable, Sendable {
    public let type: String
    public let function: LLMTool

    public init(type: String, function: LLMTool) {
        self.type = type
        self.function = function
    }
}
