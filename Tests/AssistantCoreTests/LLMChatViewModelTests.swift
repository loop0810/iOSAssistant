import XCTest
@testable import AssistantCore

@MainActor
final class LLMChatViewModelTests: XCTestCase {
    func testModelConfigIsUsedInRequest() async {
        let recordingClient = RecordingLLMClient()
        let viewModel = LLMChatViewModel(
            client: recordingClient,
            model: "configured-model"
        )

        viewModel.send(prompt: "测试模型配置")
        await waitUntilRequestFinishes(viewModel)

        let request = await recordingClient.lastRequest()
        XCTAssertEqual(request?.model, "configured-model")
    }

    func testInitialStateIsIdle() {
        let viewModel = LLMChatViewModel()

        guard case .idle = viewModel.state else {
            return XCTFail("ViewModel 初始状态应该是 idle")
        }
    }

    func testEmptyAndWhitespacePromptsAreIgnored() {
        let viewModel = LLMChatViewModel()

        viewModel.send(prompt: "")
        viewModel.send(prompt: "  \n\t ")

        guard case .idle = viewModel.state else {
            return XCTFail("空输入不应该发起请求")
        }
        XCTAssertTrue(viewModel.messages.isEmpty)
    }

    func testSendingAddsUserMessageAndMovesToSending() {
        let viewModel = LLMChatViewModel()

        viewModel.send(prompt: "  测试问题  ")

        guard case .sending = viewModel.state else {
            return XCTFail("正常输入应该进入 sending")
        }
        XCTAssertEqual(viewModel.messages.map(\.text), ["测试问题"])
    }

    func testSendingIgnoresDuplicateSend() async {
        let client = MockLLMClient(delay: .milliseconds(1))
        let viewModel = LLMChatViewModel(client: client)

        viewModel.send(prompt: "第一次")
        viewModel.send(prompt: "第二次")
        await waitUntilRequestFinishes(viewModel)

        let requestCount = await client.requestCount
        XCTAssertEqual(requestCount, 1)
        XCTAssertEqual(viewModel.messages.first?.text, "第一次")
        XCTAssertEqual(viewModel.messages.count, 2)
    }

    func testSuccessfulMockResponseAddsAssistantMessage() async {
        let response = MockLLMClient.defaultResponse
        let client = MockLLMClient(
            behavior: .success(response),
            delay: .milliseconds(1)
        )
        let viewModel = LLMChatViewModel(client: client)

        viewModel.send(prompt: "测试")
        await waitUntilRequestFinishes(viewModel)

        guard case .success = viewModel.state else {
            return XCTFail("成功响应应该进入 success")
        }
        XCTAssertEqual(viewModel.messages.count, 2)
        XCTAssertEqual(viewModel.messages.last?.role, .assistant)
        XCTAssertEqual(viewModel.messages.last?.text, response.choices[0].message.content)
    }

    func testFailedMockResponseKeepsUserMessageAndShowsError() async {
        let client = MockLLMClient(
            behavior: .failure(.simulatedFailure),
            delay: .milliseconds(1)
        )
        let viewModel = LLMChatViewModel(client: client)

        viewModel.send(prompt: "测试")
        await waitUntilRequestFinishes(viewModel)

        guard case .failure = viewModel.state else {
            return XCTFail("失败响应应该进入 failure")
        }
        XCTAssertEqual(viewModel.messages.count, 1)
        XCTAssertEqual(viewModel.messages[0].role, .user)
        XCTAssertEqual(viewModel.errorMessage, "这是一次模拟的 LLM 请求失败。")
    }

    func testCancelStopsSendingAndKeepsUserMessage() async {
        let client = MockLLMClient(delay: .seconds(1))
        let viewModel = LLMChatViewModel(client: client)

        viewModel.send(prompt: "测试")
        await waitUntilRequestStarts(client)
        viewModel.cancel()
        try? await Task.sleep(for: .milliseconds(10))

        guard case .cancel = viewModel.state else {
            return XCTFail("取消请求应该进入 cancel")
        }
        XCTAssertEqual(viewModel.messages.count, 1)
    }

    func testRetryAfterFailureSendsThePromptAgain() async {
        let client = MockLLMClient(
            behavior: .failure(.simulatedFailure),
            delay: .milliseconds(1)
        )
        let viewModel = LLMChatViewModel(client: client)

        viewModel.send(prompt: "测试")
        await waitUntilRequestFinishes(viewModel)

        await client.setBehavior(.success(MockLLMClient.defaultResponse))
        viewModel.retry()
        await waitUntilRequestFinishes(viewModel)

        guard case .success = viewModel.state else {
            return XCTFail("重试成功后应该进入 success")
        }
        let requestCount = await client.requestCount
        XCTAssertEqual(requestCount, 2)
        XCTAssertEqual(viewModel.messages.count, 3)
    }

    func testMockClientReturnsConfiguredSuccess() async throws {
        let response = MockLLMClient.defaultResponse
        let client = MockLLMClient(
            behavior: .success(response),
            delay: .zero
        )

        let result = try await client.send(DayOneRequestFactory.makeRequest(userText: "测试"))

        XCTAssertEqual(result, response)
    }

    func testMockClientThrowsConfiguredFailure() async {
        let client = MockLLMClient(
            behavior: .failure(.simulatedFailure),
            delay: .zero
        )

        do {
            _ = try await client.send(DayOneRequestFactory.makeRequest(userText: "测试"))
            XCTFail("失败模式应该抛出 MockError")
        } catch let error as MockLLMClient.MockError {
            XCTAssertEqual(error, .simulatedFailure)
        } catch {
            XCTFail("抛出了意料之外的错误：\(error)")
        }
    }

    private func waitUntilRequestStarts(_ client: MockLLMClient) async {
        for _ in 0..<100 {
            if await client.requestCount > 0 {
                return
            }
            try? await Task.sleep(for: .milliseconds(5))
        }
        XCTFail("Mock 请求没有开始")
    }

    private func waitUntilRequestFinishes(_ viewModel: LLMChatViewModel) async {
        for _ in 0..<100 {
            if case .sending = viewModel.state {
                try? await Task.sleep(for: .milliseconds(5))
            } else {
                return
            }
        }
        XCTFail("Mock 请求没有在预期时间内结束")
    }
}

private actor RecordingLLMClient: LLMClient {
    private var requests: [LLMRequest] = []

    func send(_ request: LLMRequest) async throws -> LLMResponse {
        requests.append(request)
        return MockLLMClient.defaultResponse
    }

    func lastRequest() -> LLMRequest? {
        requests.last
    }
}
