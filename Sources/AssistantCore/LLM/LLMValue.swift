//
//  LLMValue.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/14.
//

public enum LLMJSONValue: Equatable, Sendable {
    case null
    case string(String)
    case number(Double)
    case bool(Bool)
    case array([LLMJSONValue])
    case object([String: LLMJSONValue])
}

extension LLMJSONValue: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()

        // 按顺序尝试解码每一种可能的类型
        if container.decodeNil() {
            self = .null
        } else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        } else if let number = try? container.decode(Double.self) {
            self = .number(number)
        } else if let string = try? container.decode(String.self) {
            self = .string(string)
        } else if let array = try? container.decode([LLMJSONValue].self) {
            self = .array(array)
        } else if let object = try? container.decode([String: LLMJSONValue].self) {
            self = .object(object)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "无法解析为有效的 JSON 值"
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()

        switch self {
        case .null:
            try container.encodeNil()
        case .number(let value):
            try container.encode(value)
        case .string(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        case .object(let value):
            try container.encode(value)
        }
    }
}

public struct LLMJSONSchema: Codable, Equatable, Sendable {
    public let name: String
    public let schema: LLMJSONValue
    public let strict: Bool

    public init(name: String, schema: LLMJSONValue, strict: Bool = true) {
        self.name = name
        self.schema = schema
        self.strict = strict
    }
}
