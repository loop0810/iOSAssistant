//
//  LLMChatViewModel.swift
//  AINativeiOSAssistant
//
//  Created by 魏安 on 2026/8/15.
//

import Combine
import Foundation

public struct LLMChatMessage: Identifiable, Equatable, Sendable {
    public enum Role: String, Equatable, Sendable {
        case user
        case assistant
    }

    public let id: UUID
    public let role: Role
    public let text: String

    public init(id: UUID = UUID(), role: Role, text: String) {
        self.id = id
        self.role = role
        self.text = text
    }
}

/// 负责把用户动作转换成 Chat UI 状态和消息变化。
///

// @MainActor 确保该类在主线程执行
@MainActor
// 遵循 ObservableObject 使其可被观察
public final class LLMChatViewModel: ObservableObject {
    // @Published 标记的属性变化会触发UI更新
    @Published public private(set) var state: LLMChatRequestState = .idle
    @Published public private(set) var messages: [LLMChatMessage] = []
    @Published public private(set) var errorMessage: String?

    private let client: any LLMClient
    private let model:String
    private var currentTask: Task<Void, Never>?
    private var activeRequestID: UUID?
    private var currentPrompt: String?

    public init(client: any LLMClient = MockLLMClient(), model:String = "replace-with-model-name") {
        self.client = client
        self.model = model
    }

    public func send(prompt: String) {
        let trimmedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        // 空字符串及空格输入不能提交
        guard !trimmedPrompt.isEmpty else {
            return
        }

        // 发送中的请求不能重复提交。
        guard state != .sending else {
            return
        }

        let requestID = UUID()
        let request = DayOneRequestFactory.makeRequest(userText: trimmedPrompt, model: model)

        currentPrompt = trimmedPrompt
        activeRequestID = requestID
        errorMessage = nil
        messages.append(
            LLMChatMessage(role: .user, text: trimmedPrompt)
        )
        state = .sending

        let client = client
        currentTask = Task { [weak self] in
            do {
                let response = try await client.send(request)
                try Task.checkCancellation()

                guard let content = response.choices.first?.message.content,
                      !content.isEmpty else {
                    throw LLMClientError.emptyChoices
                }

                self?.completeSuccess(content, requestID: requestID)
            } catch is CancellationError {
                self?.completeCancellation(requestID: requestID)
            } catch {
                self?.completeFailure(error.localizedDescription, requestID: requestID)
            }
        }
    }

    public func cancel() {
        guard state == .sending else {
            return
        }

        activeRequestID = nil
        currentTask?.cancel()
        currentTask = nil
        errorMessage = nil
        state = .cancel
    }

    public func retry() {
        guard state == .failure, let currentPrompt else {
            return
        }

        send(prompt: currentPrompt)
    }

    private func completeSuccess(_ content: String, requestID: UUID) {
        guard activeRequestID == requestID, state == .sending else {
            return
        }

        messages.append(
            LLMChatMessage(role: .assistant, text: content)
        )
        activeRequestID = nil
        currentTask = nil
        state = .success
    }

    private func completeFailure(_ message: String, requestID: UUID) {
        guard activeRequestID == requestID, state == .sending else {
            return
        }

        activeRequestID = nil
        currentTask = nil
        errorMessage = message
        state = .failure
    }

    private func completeCancellation(requestID: UUID) {
        guard activeRequestID == requestID, state == .sending else {
            return
        }

        activeRequestID = nil
        currentTask = nil
        state = .cancel
    }
}
